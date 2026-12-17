# frozen_string_literal: true

require './specs/spec_helper'
require 'tempfile'

describe Adapters::SimpleCovJsonResult do
  ['', '[]', '{"files": {"a.py": {}}}'].each do |content|
    it "skips the per-file check with a warning for #{content.inspect}" do
      Tempfile.create(['coverage', '.json']) do |file|
        file.write(content)
        file.flush
        result = nil

        expect { result = described_class.new(coverage_json_path: file.path, minimum_coverage: '70') }
          .to output(/is not simplecov-json output/).to_stdout
        expect(result.enabled?).to be(false)
      end
    end
  end
end
