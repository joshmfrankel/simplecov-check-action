# frozen_string_literal: true

require "simplecov"
require "simplecov-json"

SIMPLECOV_PROFILE = "simplecov_check_action"

SimpleCov.profiles.define SIMPLECOV_PROFILE do
  enable_coverage :branch
  add_filter "/specs/"

  command_name ["RSpec", ENV.fetch("COVERAGE_GROUP", "")].reject(&:empty?).join(" ")

  formatter SimpleCov::Formatter::MultiFormatter.new([
    SimpleCov::Formatter::HTMLFormatter,
    SimpleCov::Formatter::JSONFormatter
  ])
end
