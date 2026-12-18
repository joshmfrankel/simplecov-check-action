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
  gem "simplecov", ENV.fetch("SIMPLECOV_REQUIREMENT", "~> 1.0")
  gem "climate_control"

  gem "simplecov-json" if ENV["SIMPLECOV_JSON_FORMATTER"] == "true"
end
