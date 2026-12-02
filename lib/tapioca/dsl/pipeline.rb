# typed: strict
# frozen_string_literal: true

module Tapioca
  module Dsl
    class Pipeline
      #: Enumerable[singleton(Compiler)]
      attr_reader :active_compilers

      #: Array[Module[top]]
      attr_reader :requested_constants

      #: Array[Pathname]
      attr_reader :requested_paths

      #: Array[Module[top]]
      attr_reader :skipped_constants

      #: ^(String error) -> void
      attr_reader :error_handler

      #: Array[String]
      attr_reader :errors

      #: (
      #|   requested_constants: Array[Module[top]],
      #|   ?requested_paths: Array[Pathname],
      #|   ?requested_compilers: Array[singleton(Compiler)],
      #|   ?excluded_compilers: Array[singleton(Compiler)],
      #|   ?error_handler: ^(String error) -> void,
      #|   ?skipped_constants: Array[Module[top]],
      #|   ?number_of_workers: Integer?,
      #|   ?compiler_options: Hash[String, untyped],
      #|   ?lsp_addon: bool
      #| ) -> void
      def initialize(
        requested_constants:,
        requested_paths: [],
        requested_compilers: [],
        excluded_compilers: [],
        error_handler: $stderr.method(:puts).to_proc,
        skipped_constants: [],
        number_of_workers: nil,
        compiler_options: {},
        lsp_addon: false
      )
        @active_compilers =
          gather_active_compilers(requested_compilers, excluded_compilers) #: Enumerable[singleton(Compiler)]
        @requested_constants = requested_constants
        @requested_paths = requested_paths
        @error_handler = error_handler
        @skipped_constants = skipped_constants
        @number_of_workers = number_of_workers
        @compiler_options = compiler_options
        @lsp_addon = lsp_addon
        @errors = [] #: Array[String]
      end

      #: [R] { (Module[top] constant, RBI::File rbi) -> R } -> Array[R]
      def run(&blk)
        constants_to_process = gather_constants(requested_constants, requested_paths, skipped_constants)
          .select { |c| Module === c } # Filter value constants out
          .sort_by! { |c| T.must(Runtime::Reflection.name_of(c)) }

        # It's OK if there are no constants to process if we received a valid file/path.
        if constants_to_process.empty? && requested_paths.none? { |p| File.exist?(p) }
          # When running within the add-on, return early so this expected case is not logged as an error
          return [] if @lsp_addon

          report_error(<<~ERROR)
            No classes/modules can be matched for RBI generation.
            Please check that the requested classes/modules include processable DSL methods.
          ERROR
          raise Tapioca::Error, ""
        end

        if defined?(::ActiveRecord::Base) && constants_to_process.any? { |c| ::ActiveRecord::Base > c }
          abort_if_pending_migrations!
        end

        result = Executor.new(
          constants_to_process,
          number_of_workers: @number_of_workers,
        ).run_in_parallel do |constant|
          rbi = rbi_for_constant(constant)
          next if rbi.nil?

          blk.call(constant, rbi)
        end

        if errors.any?
          errors.each do |msg|
            report_error(msg)
          end

          raise Tapioca::Error, ""
        end

        result.compact
      end

      #: (String error) -> void
      def add_error(error)
        @errors << error
      end

      #: (String compiler_name) -> bool
      def compiler_enabled?(compiler_name)
        potential_names = Compilers::NAMESPACES.map { |namespace| namespace + compiler_name }

        active_compilers.any? do |compiler|
          potential_names.any?(compiler.name)
        end
      end

      #: -> Array[singleton(Compiler)]
      def compilers
        @compilers ||= Runtime::Reflection.descendants_of(Compiler).sort_by do |compiler|
          T.must(compiler.name)
        end #: Array[singleton(Compiler)]?
      end

      private

      #: (Array[singleton(Compiler)] requested_compilers, Array[singleton(Compiler)] excluded_compilers) -> Enumerable[singleton(Compiler)]
      def gather_active_compilers(requested_compilers, excluded_compilers)
        active_compilers = compilers
        active_compilers -= excluded_compilers
        active_compilers &= requested_compilers unless requested_compilers.empty?
        active_compilers
      end

      #: (
      #|   Array[Module[top]] requested_constants,
      #|   Array[Pathname] requested_paths,
      #|   Array[Module[top]] skipped_constants
      #| ) -> Set[Module[top]]
      def gather_constants(requested_constants, requested_paths, skipped_constants)
        Compiler.requested_constants = requested_constants
        constants = Set.new.compare_by_identity
        active_compilers.each do |compiler|
          constants.merge(compiler.processable_constants)
        end
        constants = filter_anonymous_constants(constants)
        constants -= skipped_constants

        unless requested_constants.empty? && requested_paths.empty?
          constants &= requested_constants

          requested_and_skipped = requested_constants & skipped_constants
          if requested_and_skipped.any?
            $stderr.puts("WARNING: Requested constants are being skipped due to configuration:" \
              "#{requested_and_skipped}. Check the supplied arguments and your `sorbet/tapioca/config.yml` file.")
          end
        end
        constants
      end

      #: (Set[Module[top]] constants) -> Set[Module[top]]
      def filter_anonymous_constants(constants)
        constants.keep_if { |constant| Runtime::Reflection.name_of(constant) }
      end

      #: (Module[top] constant) -> RBI::File?
      def rbi_for_constant(constant)
        file = RBI::File.new(strictness: "true")

        active_compilers.each do |compiler_class|
          next unless compiler_class.handles?(constant)

          compiler = compiler_class.new(self, file.root, constant, @compiler_options)
          compiler.decorate
        rescue
          $stderr.puts("Error: `#{compiler_class.name}` failed to generate RBI for `#{constant}`")
          raise # This is an unexpected error, so re-raise it
        end

        return if file.root.empty?

        file
      end

      #: (String error) -> void
      def report_error(error)
        handler = error_handler
        handler.call(error)
      end

      #: -> void
      def abort_if_pending_migrations!
        # When running within the add-on, we cannot invoke the abort if pending migrations task because that will exit
        # the process and crash the Rails runtime server. Instead, the Rails add-on checks for pending migrations and
        # warns the user, so that they are aware they need to migrate their database
        return if @lsp_addon
        return if check_pending_migrations_directly!
        return unless defined?(::Rake)

        Rails.application.load_tasks

        if Rake::Task.task_defined?("db:abort_if_pending_migrations")
          Rake::Task["db:abort_if_pending_migrations"].invoke
        end
      end

      # Checks for pending migrations the way `db:abort_if_pending_migrations` does, but without
      # `Rails.application.load_tasks`, which loads every Rake task in the application and its
      # engines just to run this one. Returns `false` when the check can't be done this way,
      # so the caller falls back to the Rake task.
      #: -> bool
      def check_pending_migrations_directly!
        return false unless defined?(::ActiveRecord::Migration)
        # Not a full Rails application (e.g. a stub), so there's no `paths` to read migration directories from.
        return false unless defined?(::Rails.application) && ::Rails.application.respond_to?(:paths)
        return false if ::ActiveRecord::Base.configurations.empty?

        if ENV["CI"]
          # Notify maintainers that Rails' internals changed from what this code expects. Every Rails version Tapioca
          # supports has these, so outside of CI we don't pay for checking them on every run.
          raise "`ActiveRecord::Migration.check_all_pending!` is missing" unless
            ::ActiveRecord::Migration.respond_to?(:check_all_pending!)
          raise "`ActiveRecord::Tasks::DatabaseTasks.migrations_paths` is missing" unless
            defined?(::ActiveRecord::Tasks::DatabaseTasks) &&
              ::ActiveRecord::Tasks::DatabaseTasks.respond_to?(:migrations_paths)
        end

        # `db:load_config` does this before the Rake task runs, so migration paths added through
        # `paths["db/migrate"]` (for example by engines) are checked too.
        ::ActiveRecord::Migrator.migrations_paths = ::ActiveRecord::Tasks::DatabaseTasks.migrations_paths

        ::ActiveRecord::Migration.check_all_pending!
        true
      rescue ::ActiveRecord::PendingMigrationError => e
        report_error(e.message)
        raise Tapioca::Error, ""
      end
    end
  end
end
