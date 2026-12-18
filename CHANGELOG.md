# Unreleased

FEATURES
- Support and document merged coverage from parallel jobs, and dogfood it in this repo's workflow
- Write a coverage summary card to the GitHub Actions job Summary tab
- Make SimpleCov 1.x the primary coverage flow and support native coverage JSON reports with opt-in per-file checks
- Ruby 4.0.10 upgrade

FIXES
- Skip the per-file check with a warning, instead of crashing, when `coverage_json_path` isn't simplecov-json output
- Pin Docker base image to an immutable digest and run the action as non-root `appuser` [41](https://github.com/joshmfrankel/simplecov-check-action/pull/41)

DEPRECATIONS
- Support for `simplecov-json` reports is deprecated and will be removed in the next release; upgrade to SimpleCov 1.x and remove the `simplecov-json` gem

# 1.1.0

- Dockerfile moves to slim from alpine [19](https://github.com/joshmfrankel/simplecov-check-action/pull/19)
- Ensure Configuration object retains fallbacks from action.yml [32](https://github.com/joshmfrankel/simplecov-check-action/pull/32)
- Upgrade to Ruby 3.4.2 [31](https://github.com/joshmfrankel/simplecov-check-action/pull/31)
- Configurable failure status [15](https://github.com/joshmfrankel/simplecov-check-action/pull/15)
- Document workflow permissions for a Personal Access Token [14](https://github.com/joshmfrankel/simplecov-check-action/pull/14)
- Configurable `github_repo_api_url` for GitHub Enterprise Server [20](https://github.com/joshmfrankel/simplecov-check-action/pull/20)
- README fix and WebMock tweaks [18](https://github.com/joshmfrankel/simplecov-check-action/pull/18)
- README development section [27](https://github.com/joshmfrankel/simplecov-check-action/pull/27)
- Bump rexml from 3.2.5 to 3.3.3 [24](https://github.com/joshmfrankel/simplecov-check-action/pull/24)
- Bump rexml from 3.3.3 to 3.3.9 [28](https://github.com/joshmfrankel/simplecov-check-action/pull/28)
- Finalize Docker/GHES integration specs [33](https://github.com/joshmfrankel/simplecov-check-action/pull/33)
- Pull request template with release-oriented sections [34](https://github.com/joshmfrankel/simplecov-check-action/pull/34)

# 1.0.0

Stable version release

- Add `minimum_file_coverage` input [5](https://github.com/joshmfrankel/simplecov-check-action/pull/5)
- Add parallel SimpleCov FAQ to the README
- Add LICENSE

# 0.9.1

- Rename package and plugin for marketplace listing

# 0.9

- GitHub Check run for SimpleCov line or branch coverage [3](https://github.com/joshmfrankel/simplecov-check-action/pull/3)
- Resolve owner, repo, and PR head SHA from the webhook payload
- Debug flag and optional event logging
- README: examples, screenshots, and advanced configuration
