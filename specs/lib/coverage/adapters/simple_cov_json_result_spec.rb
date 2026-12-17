# frozen_string_literal: true

require './specs/spec_helper'
require 'tempfile'

describe Adapters::SimpleCovJsonResult do
  def build_result(coverage_json_path, minimum_coverage: 70)
    described_class.new(
      coverage_json_path: coverage_json_path,
      minimum_coverage: minimum_coverage
    )
  end

  def with_coverage_file(content)
    Tempfile.create(['coverage', '.json']) do |file|
      file.write(content)
      file.flush
      yield(file.path)
    end
  end

  def native_coverage(schema_version: '1.0')
    {
      'meta' => { 'schema_version' => schema_version },
      'coverage' => {
        'lib/example.rb' => { 'lines_covered_percent' => 75.0 }
      }
    }
  end

  describe 'legacy simplecov-json results' do
    it 'remains enabled, reports files below the threshold, and warns that simplecov-json is deprecated' do
      result = nil

      expect do
        result = build_result('specs/fakes/optional_fake_simplecov_json.json', minimum_coverage: 99)
      end.to output(/simplecov-json support will be removed in the next release/).to_stdout

      expect(result).to be_enabled
      expect(result.total_files_failing_coverage).to eq(4)
    end

    it 'defaults to 70 percent when minimum_coverage is not configured' do
      result = nil

      expect do
        result = build_result('specs/fakes/optional_fake_simplecov_json.json', minimum_coverage: nil)
      end.to output(/uses the deprecated simplecov-json format/).to_stdout

      expect(result).to be_enabled
      expect(result.minimum_coverage).to eq(70.0)
      expect(result.total_files_failing_coverage).to eq(1)
    end
  end

  describe 'native SimpleCov 1.x results' do
    it 'normalizes line coverage and applies an explicit threshold' do
      result = build_result('specs/fakes/fake_simplecov_1_coverage.json', minimum_coverage: 70)
      failing_files = []
      result.each { |file| failing_files << file }

      expect(result).to be_enabled
      expect(result).not_to be_passed
      expect(failing_files).to eq([
                                    {
                                      'filename' => 'lib/coverage/check_action.rb',
                                      'covered_percent' => 50.0
                                    }
                                  ])
    end

    it 'skips per-file checks when minimum_coverage is not configured' do
      result = nil

      expect do
        result = build_result('specs/fakes/fake_simplecov_1_coverage.json', minimum_coverage: nil)
      end.to output(/set minimum_file_coverage/).to_stdout

      expect(result).not_to be_enabled
      expect(result).to be_passed
      expect(result.skip_reason).to eq(
        'set minimum_file_coverage to enable per-file checks for native SimpleCov 1.x reports'
      )
    end

    it 'accepts additive 1.x schema versions' do
      with_coverage_file(native_coverage(schema_version: '1.1').to_json) do |path|
        result = build_result(path)

        expect(result).to be_enabled
        expect(result).to be_passed
      end
    end

    it 'skips unsupported major schema versions with a warning' do
      with_coverage_file(native_coverage(schema_version: '2.0').to_json) do |path|
        result = nil

        expect do
          result = build_result(path)
        end.to output(/native SimpleCov schema version "2.0" is not supported/).to_stdout

        expect(result).not_to be_enabled
        expect(result).to be_passed
      end
    end

    it 'skips native coverage without line percentages' do
      coverage = native_coverage
      coverage['coverage']['lib/example.rb'].delete('lines_covered_percent')

      with_coverage_file(coverage.to_json) do |path|
        result = nil

        expect do
          result = build_result(path)
        end.to output(/does not contain per-file line coverage percentages/).to_stdout

        expect(result).not_to be_enabled
      end
    end
  end

  describe 'minimum coverage parsing' do
    it 'treats a blank minimum_coverage as unconfigured' do
      result = nil

      expect do
        result = build_result('specs/fakes/fake_simplecov_1_coverage.json', minimum_coverage: '   ')
      end.to output(/set minimum_file_coverage/).to_stdout

      expect(result).not_to be_enabled
    end

    it 'raises a clear error when minimum_coverage is not a number' do
      expect do
        build_result('specs/fakes/fake_simplecov_1_coverage.json', minimum_coverage: 'abc')
      end.to raise_error(ArgumentError, /minimum_file_coverage must be a number, got "abc"/)
    end
  end

  describe 'an unreadable coverage file' do
    it 'disables per-file coverage checks' do
      result = build_result('specs/fakes/does_not_exist.json', minimum_coverage: 70)

      expect(result).not_to be_enabled
      expect(result).to be_passed
    end
  end

  describe 'unsupported coverage formats' do
    ['', '[]', '{"files": {"a.py": {}}}', '{"meta": {"simplecov_version": "0.22.0"}, "coverage": {}}'].each do |content|
      it "skips the per-file check with a warning for #{content.inspect}" do
        with_coverage_file(content) do |path|
          result = nil

          expect do
            result = build_result(path)
          end.to output(/is not a supported SimpleCov coverage report/).to_stdout

          expect(result).not_to be_enabled
          expect(result).to be_passed
        end
      end
    end
  end
end
