# frozen_string_literal: true

# SimpleCovJsonResults is a Value object for interacting with SimpleCov-json results
#
# Note: This class depends heavily on client using the `simplecov-json` gem.
#       The per-file check is skipped unless the coverage file exists and has
#       simplecov-json's `files` key.
module Adapters
  class SimpleCovJsonResult
    attr_reader :failing_coverage, :minimum_coverage

    def initialize(coverage_json_path:, minimum_coverage:)
      @coverage_json_path = coverage_json_path
      @minimum_coverage = Float(minimum_coverage)
      @readable = File.file?(@coverage_json_path) && File.readable?(@coverage_json_path)
      @files = read_files
      @failing_coverage = set_failing_coverage if enabled?

      if Configuration.debug_mode? && !@readable
        $stdout.puts <<~JSON
          #{@coverage_json_path} was not a valid Simplecov-json output file.

          Make sure that you have the gem in your Gemfile and have configured
          your SimpleCov.formatters correctly in your test suite.
        JSON
      end

      warn_unsupported_format if unsupported_format?
    end

    def enabled?
      !@files.nil?
    end

    def unsupported_format?
      @readable && !enabled?
    end

    def passed?
      @failing_coverage.empty?
    end

    def each
      @failing_coverage.sort_by do |coverage|
        coverage["covered_percent"]
      end.each do |result|
        yield(result)
      end
    end

    def total_files_failing_coverage
      @failing_coverage.size
    end

    private

    def read_files
      return unless @readable

      json = JSON.parse(File.read(@coverage_json_path))
      files = json["files"] if json.is_a?(Hash)
      files if files.is_a?(Array)
    rescue JSON::ParserError
      nil
    end

    def set_failing_coverage
      @files.select do |file|
        file["covered_percent"] < @minimum_coverage
      end
    end

    def warn_unsupported_format
      $stdout.puts <<~TEXT
        #{@coverage_json_path} is not simplecov-json output, so the per-file coverage check was skipped.

        SimpleCov's built-in JSON formatter and undercover's formatter also write coverage/coverage.json.
        Point `coverage_json_path` at simplecov-json's output, or set it to a path that does not exist to silence this.
      TEXT
    end
  end
end
