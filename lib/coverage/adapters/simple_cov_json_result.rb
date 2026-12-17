# frozen_string_literal: true

module Adapters
  class SimpleCovJsonResult
    LEGACY_DEFAULT_MINIMUM_COVERAGE = 70.0
    SUPPORTED_NATIVE_SCHEMA_MAJOR = "1"
    UNSUPPORTED_FORMAT_REASON = "coverage JSON is not a supported SimpleCov coverage report"

    attr_reader :failing_coverage, :minimum_coverage, :skip_reason

    def initialize(coverage_json_path:, minimum_coverage:)
      @coverage_json_path = coverage_json_path
      @configured_minimum_coverage = parse_minimum_coverage(minimum_coverage)
      @readable = File.file?(@coverage_json_path) && File.readable?(@coverage_json_path)
      @format, @files, @skip_reason = read_coverage
      @minimum_coverage = effective_minimum_coverage
      @skip_reason = native_unconfigured_reason if native_unconfigured?
      @failing_coverage = set_failing_coverage
      warn_deprecated_legacy_format if @format == :legacy

      if Configuration.debug_mode? && !@readable
        $stdout.puts <<~JSON
          #{@coverage_json_path} was not a readable SimpleCov coverage JSON file.

          Make sure your test suite generated a coverage report, or set coverage_json_path
          to the correct file.
        JSON
      end

      warn_skip_reason if skipped?
    end

    def enabled?
      !@files.nil? && !@minimum_coverage.nil?
    end

    def skipped?
      !@skip_reason.nil?
    end

    def passed?
      @failing_coverage.empty?
    end

    def each(&block)
      @failing_coverage.sort_by { |coverage| coverage["covered_percent"] }.each(&block)
    end

    def total_files_failing_coverage
      @failing_coverage.size
    end

    private

    def parse_minimum_coverage(minimum_coverage)
      return if minimum_coverage.nil?

      value = minimum_coverage.to_s.strip
      return if value.empty?

      Float(value)
    rescue ArgumentError
      raise ArgumentError, "minimum_file_coverage must be a number, got #{minimum_coverage.inspect}"
    end

    def read_coverage
      return [nil, nil, nil] unless @readable

      json = JSON.parse(File.read(@coverage_json_path))
      return [nil, nil, UNSUPPORTED_FORMAT_REASON] unless json.is_a?(Hash)

      return read_native_coverage(json) if native_coverage?(json)

      files = json["files"]
      return [:legacy, files, nil] if files.is_a?(Array)

      [nil, nil, UNSUPPORTED_FORMAT_REASON]
    rescue JSON::ParserError
      [nil, nil, UNSUPPORTED_FORMAT_REASON]
    end

    def native_coverage?(json)
      json["meta"].is_a?(Hash) && json["coverage"].is_a?(Hash)
    end

    def read_native_coverage(json)
      schema_version = json.dig("meta", "schema_version")
      return [nil, nil, UNSUPPORTED_FORMAT_REASON] if schema_version.nil? || schema_version.to_s.empty?

      schema_major = schema_version.to_s.split(".").first
      unless schema_major == SUPPORTED_NATIVE_SCHEMA_MAJOR
        return [:native, nil, "native SimpleCov schema version #{schema_version.inspect} is not supported"]
      end

      files = json["coverage"].map do |filename, coverage|
        covered_percent = coverage["lines_covered_percent"] if coverage.is_a?(Hash)
        {
          "filename" => filename,
          "covered_percent" => covered_percent
        }
      end

      valid = files.all? do |file|
        file["filename"].is_a?(String) && file["covered_percent"].is_a?(Numeric)
      end
      unless valid
        return [:native, nil, "native SimpleCov report does not contain per-file line coverage percentages"]
      end

      [:native, files, nil]
    end

    def effective_minimum_coverage
      return @configured_minimum_coverage unless @configured_minimum_coverage.nil?
      return LEGACY_DEFAULT_MINIMUM_COVERAGE if @format == :legacy && !@files.nil?

      nil
    end

    def native_unconfigured?
      @format == :native && !@files.nil? && @configured_minimum_coverage.nil?
    end

    def native_unconfigured_reason
      "set minimum_file_coverage to enable per-file checks for native SimpleCov 1.x reports"
    end

    def set_failing_coverage
      return [] unless enabled?

      @files.select do |file|
        file["covered_percent"] < @minimum_coverage
      end
    end

    def warn_skip_reason
      if @skip_reason == UNSUPPORTED_FORMAT_REASON
        $stdout.puts <<~TEXT
          #{@coverage_json_path} is not a supported SimpleCov coverage report, so the per-file coverage check was skipped.

          SimpleCov's 0.x built-in JSON formatter and undercover's formatter also write coverage/coverage.json without per-file percentages.
          For SimpleCov 1.x, keep coverage_json_path pointed at the native report.
          For legacy simplecov-json reports, point `coverage_json_path` at simplecov-json's output, or set it to a path that does not exist to silence this.
        TEXT
      else
        $stdout.puts "#{@coverage_json_path} per-file coverage check was skipped: #{@skip_reason}"
      end
    end

    def warn_deprecated_legacy_format
      $stdout.puts <<~TEXT
        #{@coverage_json_path} uses the deprecated simplecov-json format.
        simplecov-json support will be removed in the next release. Upgrade to SimpleCov 1.x and remove the simplecov-json gem.
      TEXT
    end
  end
end
