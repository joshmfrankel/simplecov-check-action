# frozen_string_literal: true

require_relative "../specs/simplecov_profile"

SimpleCov.collate Dir["coverage-*/.resultset.json"], SIMPLECOV_PROFILE
