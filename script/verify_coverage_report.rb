# frozen_string_literal: true

require "json"
require_relative "../lib/coverage/configuration"
require_relative "../lib/coverage/adapters/simple_cov_json_result"

label = ARGV.fetch(0)
minimum_coverage = ARGV.fetch(1)
result = Adapters::SimpleCovJsonResult.new(
  coverage_json_path: "coverage/coverage.json",
  minimum_coverage: minimum_coverage
)
abort("#{label} coverage report was not accepted") unless result.enabled? && result.passed?
