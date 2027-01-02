source 'https://rubygems.org'

# Load environment variables
gem 'dotenv', require: 'dotenv/load'

gem 'rails', '8.1.4.1'

gem 'rake'
gem 'pg'
gem 'authlogic'
gem 'will_paginate'
gem 'json'
gem 'csv'
gem 'delayed_job_active_record'
gem 'whenever'
gem 'appsignal'
gem 'faraday'
gem 'faraday-follow_redirects'
gem 'faraday-net_http_persistent'
gem 'sprockets-rails'
gem 'sass'
gem 'textacular'
gem 'terser'
gem 'bcrypt'
gem 'faker', require: false
gem 'slack-notifier'
gem 'daemons'
gem 'jquery-rails'
gem 'delayed-web'
gem 'connection_pool'
gem 'lograge'
gem 'logstash-logger'
gem 'jbuilder'
gem 'kt-paperclip'
gem 'maxminddb'
gem 'redcarpet'
gem 'scrypt'
gem 'webrick'
gem 'puma', '~> 8.1'
gem 'ffi', force_ruby_platform: true

gem 'aws-sdk-codedeploy'
gem 'aws-sdk-s3'
gem 'savon'

group :development, :test do
  gem 'brakeman', require: false
  gem 'bundler-audit', require: false
  gem 'rspec-rails'
  gem 'pry'
end

group :test do
  gem 'nokogiri'
  gem 'shoulda-matchers'
  gem 'cucumber-rails', require: false
  # multi_test 2.0 removed the Minitest autorun shim that cucumber-rails 4.2
  # relies on, so Minitest runs after cucumber and fails the build.
  # Remove once fixed upstream:
  #   https://github.com/cucumber/multi_test/issues/143
  #   https://github.com/cucumber/cucumber-rails/issues/629
  gem 'multi_test', '~> 1.1'
  gem 'database_cleaner'
  gem 'capybara'
  gem 'factory_bot_rails'
  gem 'email_spec'
  gem 'launchy'
  gem 'selenium-webdriver'
  gem 'webmock'
  gem 'rails-controller-testing'
end
