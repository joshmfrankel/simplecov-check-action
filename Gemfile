source "https://rubygems.org"

group :development do
  gem "rubocop"
end

group :test do
  gem "ostruct" # pry 0.14 needs it on Ruby 4, and pry-nav pins pry below 0.15
  gem "pry"
  gem "pry-nav"
  gem "rspec"
  gem "webmock"
  if ENV["SIMPLECOV_REQUIREMENT"]
    gem "simplecov", ENV.fetch("SIMPLECOV_REQUIREMENT")
  else
    gem "simplecov"
  end
  gem "climate_control"

  # Optional for more robust reporting
  gem "simplecov-json" unless ENV["SIMPLECOV_JSON_FORMATTER"] == "false"
end
