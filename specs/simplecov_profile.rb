# frozen_string_literal: true

require "simplecov"
require "simplecov-json" if Gem::Version.new(SimpleCov::VERSION) < Gem::Version.new("1.0.0")

SIMPLECOV_PROFILE = "simplecov_check_action"

SimpleCov.profiles.define SIMPLECOV_PROFILE do
  enable_coverage :branch
  if Gem::Version.new(SimpleCov::VERSION) >= Gem::Version.new("1.0.0")
    skip "/specs/"
  else
    add_filter "/specs/"
  end

  command_name ["RSpec", ENV.fetch("COVERAGE_GROUP", "")].reject(&:empty?).join(" ")

  if Gem::Version.new(SimpleCov::VERSION) < Gem::Version.new("1.0.0")
    formatter SimpleCov::Formatter::MultiFormatter.new([
      SimpleCov::Formatter::HTMLFormatter,
      SimpleCov::Formatter::JSONFormatter
    ])
  end
end
