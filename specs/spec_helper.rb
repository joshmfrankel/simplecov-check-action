# frozen_string_literal: true

require_relative "simplecov_profile"
SimpleCov.start SIMPLECOV_PROFILE

require "net/http"
require "webmock/rspec"
require "json"
require "pry"
require "time"
require "climate_control"

ENV.delete("GITHUB_STEP_SUMMARY")

require_relative "../lib/coverage/check_action"
require_relative "../lib/coverage/configuration"
require_relative "../lib/coverage/utils/request"
require_relative "../lib/coverage/utils/retrieve_commit_sha"
require_relative "../lib/coverage/adapters/github_end_check_payload"
require_relative "../lib/coverage/adapters/simple_cov_result"
require_relative "../lib/coverage/adapters/simple_cov_json_result"
require_relative "../lib/coverage/formatters/start_check_run"
require_relative "../lib/coverage/formatters/end_check_run"
require_relative "../lib/coverage/formatters/step_summary"
