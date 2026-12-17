# frozen_string_literal: true

require "./specs/spec_helper"
require "tempfile"

describe Formatters::StepSummary do
  let(:payload_adapter) { instance_double(Adapters::GithubEndCheckPayload) }

  before do
    allow(payload_adapter).to receive(:title).and_return("97.77% covered (minimum 90.0%)")
    allow(payload_adapter).to receive(:summary).and_return(
      "* 97.77% covered\n* 90.0% minimum coverage for suite\n"
    )
    allow(payload_adapter).to receive(:details_markdown).and_return(nil)
  end

  it "writes a passing coverage summary" do
    Tempfile.create("step-summary") do |file|
      described_class.new(payload_adapter: payload_adapter).write(file.path)

      expect(File.read(file.path)).to eq(<<~MARKDOWN)
        ## SimpleCov+ coverage

        **97.77% covered (minimum 90.0%)**

        * 97.77% covered
        * 90.0% minimum coverage for suite
      MARKDOWN
    end
  end

  it "includes failing file details when present" do
    allow(payload_adapter).to receive(:details_markdown).and_return(
      "### Failed because the following files were below the minimum coverage\n" \
      "| % | File |\n" \
      "| ---- | -------- |\n" \
      "| 50.0 | lib/coverage/check_action.rb |\n"
    )

    Tempfile.create("step-summary") do |file|
      described_class.new(payload_adapter: payload_adapter).write(file.path)

      expect(File.read(file.path)).to include("| 50.0 | lib/coverage/check_action.rb |")
    end
  end

  it "appends to an existing step summary" do
    Tempfile.create("step-summary") do |file|
      File.write(file.path, "Existing content\n")
      described_class.new(payload_adapter: payload_adapter).write(file.path)

      expect(File.read(file.path)).to start_with("Existing content\n## SimpleCov+ coverage")
    end
  end

  it "does nothing when the step summary path is missing or empty" do
    summary = described_class.new(payload_adapter: payload_adapter)
    expect(File).not_to receive(:open)

    expect { summary.write(nil) }.not_to output.to_stdout
    expect { summary.write("") }.not_to output.to_stdout
  end

  it "warns and continues when the step summary cannot be written" do
    summary = described_class.new(payload_adapter: payload_adapter)
    allow(File).to receive(:open).and_raise(Errno::EACCES, "step_summary")

    expect do
      summary.write("step_summary")
    end.to output(/step_summary could not be written/).to_stdout
  end
end
