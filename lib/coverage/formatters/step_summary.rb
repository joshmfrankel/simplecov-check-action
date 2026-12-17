# frozen_string_literal: true

module Formatters
  class StepSummary
    def initialize(payload_adapter:)
      @payload_adapter = payload_adapter
    end

    def write(path = ENV["GITHUB_STEP_SUMMARY"])
      return if path.nil? || path.empty?

      File.open(path, "a") do |file|
        file.puts "## SimpleCov+ coverage"
        file.puts
        file.puts "**#{@payload_adapter.title}**"
        file.puts
        file.puts @payload_adapter.summary
        file.puts @payload_adapter.text unless @payload_adapter.text == "No details to show"
      end
    end
  end
end
