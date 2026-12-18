# SimpleCov+ Action

A Github check action which displays failing test coverage from SimpleCov while providing the option
to fail a build based on minimum coverage threshold.

![Github PR Check UI](img/simple-cov-check-basic.png)

Want to see more examples of this check in action? :wink: See [screenshots.md](/screenshots.md)

## Basic Installation

In order for SimpleCov+ Action to function properly, you first need the simplecov gem. See [Getting Started](https://github.com/simplecov-ruby/simplecov#getting-started).

Assuming you've followed the guide above (you have the gem in your Gemfile and have properly setup test_helper.rb), then the only other step is to utilize the Github action within your workflow.

```yml
# However you run your tests to generate code coverage
- name: Run my tests
  run: |
    bundle exec rspec specs/

# Minimum configuration
- uses: joshmfrankel/simplecov-check-action@main
  with:
    github_token: ${{ secrets.GITHUB_TOKEN }}
```

## Configuration Options

See [https://github.com/joshmfrankel/simplecov-check-action/blob/main/action.yml](https://github.com/joshmfrankel/simplecov-check-action/blob/main/action.yml) for all available options and their defaults.

Most useful is the **minimum_suite_coverage** option as it allows specification as to the value at which a failure result should be produced.

## Advanced Installation

The advanced installation switches the coverage failing mode from **overall test coverage** to **per file coverage**. This is similar to the `minimum_coverage_by_file` option that SimpleCov provides. See [minimum_coverage_by_file](https://github.com/simplecov-ruby/simplecov#minimum-coverage-by-file)

### SimpleCov 1.x

SimpleCov 1.x is the primary supported coverage flow. Its HTML formatter writes `coverage/coverage.json` in SimpleCov's native schema, and SimpleCov+ Action reads per-file `lines_covered_percent` values from that report. Per-file enforcement is opt-in: set `minimum_file_coverage` explicitly in your workflow to enable it.

```yml
- uses: joshmfrankel/simplecov-check-action@main
  with:
    github_token: ${{ secrets.GITHUB_TOKEN }}
    minimum_file_coverage: 70
```

If `minimum_file_coverage` is omitted, suite coverage is still checked and the per-file check is skipped. Set `minimum_file_coverage: 0` to disable per-file failures.

### SimpleCov 0.x

> [!WARNING]
> SimpleCov 0.x and `simplecov-json` support is deprecated and will be removed in the next release. Upgrade to SimpleCov 1.x and remove the `simplecov-json` gem.

To activate per-file coverage checks with older SimpleCov versions, configure the [simplecov-json](https://github.com/vicentllongo/simplecov-json) gem. Set up both the standard formatter and JSON formatter in your `test_helper.rb` or `spec_helper.rb`:

```ruby
require "simplecov"
require "simplecov-json"
SimpleCov.formatters = SimpleCov::Formatter::MultiFormatter.new([
  SimpleCov::Formatter::HTMLFormatter,
  SimpleCov::Formatter::JSONFormatter
])
SimpleCov.start do
  # your config
end
```

When a deprecated legacy `simplecov-json` report is present and `minimum_file_coverage` is omitted, it defaults to 70%.

One large benefit to this approach is that your code coverage minimum threshold is less skewed by outlier results. Said best by the SimpleCov documentation:

> You can define the minimum coverage by file percentage expected... This is useful to help ensure coverage is relatively consistent, rather than being skewed by particularly good or bad areas of the code.

## Example configuration

Still struggling to set this up? SimpleCov+ Action utilizes itself within a Github workflow. You can view the workflow and the spec_helper files for a good example of how to configure this check.

[Example Github Workflow](/.github/workflows/testing.yml)

[Example Spec Helper SimpleCov Setup](/specs/spec_helper.rb)

## Parallel Jobs

When your tests run across several jobs (a matrix, or unit and feature specs split apart), each job sees only part of the coverage. Merge the results first, then run SimpleCov+ Action once on the merged result:

1. Give each job its own SimpleCov command name.
2. Upload each job's `coverage/.resultset.json` as an artifact.
3. In a final job, download the artifacts, merge them with `SimpleCov.collate`, and run the action.

This repository runs this setup in its own CI: see [`.github/workflows/testing.yml`](https://github.com/joshmfrankel/simplecov-check-action/blob/main/.github/workflows/testing.yml), with [`specs/simplecov_profile.rb`](https://github.com/joshmfrankel/simplecov-check-action/blob/main/specs/simplecov_profile.rb) and [`script/collate_coverage.rb`](https://github.com/joshmfrankel/simplecov-check-action/blob/main/script/collate_coverage.rb).

Define your SimpleCov setup as a profile, so the test jobs and the merge use the same filters and formatters:

```ruby
# spec/simplecov_profile.rb
require "simplecov"
require "simplecov-json" if Gem::Version.new(SimpleCov::VERSION) < Gem::Version.new("1.0.0")

SimpleCov.profiles.define "my_app" do
  load_profile "rails" # for Rails apps
  enable_coverage :branch
  command_name ["RSpec", ENV.fetch("COVERAGE_GROUP", "")].reject(&:empty?).join(" ")
  if Gem::Version.new(SimpleCov::VERSION) < Gem::Version.new("1.0.0")
    formatter SimpleCov::Formatter::MultiFormatter.new([
      SimpleCov::Formatter::HTMLFormatter,
      SimpleCov::Formatter::JSONFormatter
    ])
  end
end
```

```ruby
# spec/spec_helper.rb
require_relative "simplecov_profile"
SimpleCov.start "my_app"
```

```ruby
# script/collate_coverage.rb
require_relative "../spec/simplecov_profile"
SimpleCov.collate Dir["coverage-*/.resultset.json"], "my_app"
```

```yml
jobs:
  rspec:
    runs-on: ubuntu-latest
    strategy:
      matrix:
        group: [1, 2, 3]
    steps:
      - uses: actions/checkout@v7
      - uses: ruby/setup-ruby@v1
        with:
          bundler-cache: true
      - name: Run my tests
        env:
          COVERAGE_GROUP: ${{ matrix.group }}
        run: bundle exec parallel_rspec -n 3 --only-group ${{ matrix.group }} spec
      - uses: actions/upload-artifact@v7
        with:
          name: coverage-${{ matrix.group }}
          path: coverage/.resultset.json
          include-hidden-files: true
          if-no-files-found: error

  coverage:
    needs: rspec
    runs-on: ubuntu-latest
    permissions:
      checks: write
      contents: read
    steps:
      - uses: actions/checkout@v7
      - uses: ruby/setup-ruby@v1
        with:
          bundler-cache: true
      - uses: actions/download-artifact@v8
        with:
          pattern: coverage-*
      - run: bundle exec ruby script/collate_coverage.rb
      - uses: joshmfrankel/simplecov-check-action@main
        with:
          github_token: ${{ secrets.GITHUB_TOKEN }}
```

Things that break the merge:

- **Merging somewhere the source isn't.** SimpleCov drops any file that isn't on disk at the path recorded in the resultset. Check out the repo in the merge job, on the same runner type as the test jobs.
- **Setting `minimum_coverage` in the profile.** Each job's partial coverage fails it, and SimpleCov skips writing `.last_run.json` when it fails. Let this action enforce the minimum instead.
- **Running the merge after a failed test job.** Coverage is then incomplete. `needs:` skips the coverage job when a test job fails, so don't add `if: always()` to it.

## FAQs

First off there is a `debug` option which prints many of the API calls made to Github. This can be helpful for diagnosing faults in SimpleCov+ Action.

### I don't want to fail coverage on a per-file basis

For legacy `simplecov-json` reports (deprecated), SimpleCov+ Action fails CI
when any file is below `minimum_file_coverage`, which defaults to 70%. Set
`minimum_file_coverage` to 0 to disable per-file failures.

For native SimpleCov 1.x reports, per-file checks only run when
`minimum_file_coverage` is set explicitly. Omit it or set it to 0 to disable
per-file failures.

### The log says my coverage.json "is not a supported SimpleCov coverage report"

SimpleCov's 0.x built-in JSON formatter and undercover's formatter also write
`coverage/coverage.json`, in formats without per-file percentages. SimpleCov+
Action then skips the per-file check and still checks suite coverage. Point
`coverage_json_path` at SimpleCov 1.x's native report, or at simplecov-json's
output for legacy SimpleCov 0.x, to keep the per-file check.

For native SimpleCov 1.x reports, set `minimum_file_coverage` explicitly to
enable per-file checks.

### Where can I see coverage in the workflow Summary?

SimpleCov+ Action writes a coverage summary card to the job's Summary tab using
`$GITHUB_STEP_SUMMARY`. The GitHub check run still appears with the commit's
checks, while the summary card appears in the workflow run that called the
action.

### My Code Coverage isn't accurate for Rails parallelize

Use the following configuration within your test_helper.rb or spec_helper.rb:

```ruby

# inside test_helper.rb or spec_helper.rb
class ActiveSupport::TestCase
  parallelize(workers: :number_of_processors)

  parallelize_setup do |worker|
    SimpleCov.command_name "#{SimpleCov.command_name}-#{worker}"
  end

  parallelize_teardown do
    SimpleCov.result
  end
end
```

Additionally, make sure that your test environment is eager loading your application. This ensures that SimpleCov picks up coverage for all files accurately.

```ruby
# config/environments/test.rb
Rails.application.configure do
  # many more configs...

  # Note: ENV["CI"] is set to true by default from Github in the testing environment
  config.eager_load = ENV["CI"].present?

  # some more configs...
end
```

## Development Setup

```bash
git clone git@github.com:joshmfrankel/simplecov-check-action.git
cd simplecov-check-action
bundle install
bundle exec rspec specs
```

CI runs the suite against SimpleCov 1.x by default and against SimpleCov 0.22 with `simplecov-json` in a legacy fallback job. Run the legacy dependency set locally with:

```bash
BUNDLE_GEMFILE=gemfiles/simplecov_0_22.gemfile bundle install
BUNDLE_GEMFILE=gemfiles/simplecov_0_22.gemfile bundle exec rspec specs
```

# Contributing

- Use the Pull Request template
- Describe Why the change is necessary and what is included in the change
- Include screenshots if necessary
- PRs without description will be closed 😬
