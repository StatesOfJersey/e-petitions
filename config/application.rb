require_relative "boot"
require_relative "../lib/strip_forwarded_host"

require "rails"
# Pick the frameworks you want:
require "active_model/railtie"
require "active_job/railtie"
require "active_record/railtie"
require "action_controller/railtie"
require "action_mailer/railtie"
require "action_view/railtie"
require "sprockets/railtie"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module Jpets
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 8.1

    # Please, add to the `ignore` list any other `lib` subdirectories that do
    # not contain `.rb` files, or that should not be reloaded or eager loaded.
    # Common ones are `templates`, `generators`, or `middleware`, for example.
    config.autoload_lib(ignore: %w[assets tasks])

    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be overridden in specific environments using the files
    # in config/environments, which are processed later.
    #
    # config.time_zone = "Central Time (US & Canada)"
    # config.eager_load_paths << Rails.root.join("extras")

    # Set Time.zone default to the specified zone and make Active Record auto-convert to this zone.
    # Run "rake -D time" for a list of tasks for finding time zone names. Default is UTC.
    config.time_zone = "London"

    # The default locale is :en and all translations from config/locales/*.rb,yml are auto loaded.
    # config.i18n.load_path += Dir[Rails.root.join("my", "locales", "*.{rb,yml}").to_s]
    config.i18n.default_locale = :"en-GB"
    config.i18n.fallbacks = %i[en-GB]

    # Configure Active Record to use cache versioning
    config.active_record.cache_versioning = false

    # Configure Active Job queue adapter
    config.active_job.queue_adapter = :delayed_job

    # Remove the error wrapper from around the form element
    config.action_view.field_error_proc = -> (html_tag, instance) { html_tag }

    # Disable the default preload links header
    config.action_view.preload_links_header = false

    # Add additional exceptions to the rescue responses
    config.action_dispatch.rescue_responses.merge!(
      "Site::ServiceUnavailable" => :service_unavailable,
      "BulkVerification::InvalidBulkRequest" => :bad_request,
      "Admin::AccessDenied" => :forbidden
    )

    # Remove headers that override the request host and remote ip so that a
    # client can't spoof them. Nothing in front of the application sets them.
    config.middleware.insert 0, StripForwardedHost

    # Don't generate system test files.
    config.generators.system_tests = nil
  end
end
