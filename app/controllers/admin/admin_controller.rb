module Admin
  class AccessDenied < RuntimeError; end

  class AdminController < ApplicationController
    include Authentication, FlashI18n, FlashRender

    # Resetting the session doesn't log out an admin user because Authlogic
    # also persists the login in the admin_user_credentials cookie, so raise
    # an error instead when the token doesn't match.
    protect_from_forgery with: :exception, prepend: true

    skip_before_action :service_unavailable
    skip_before_action :authenticate

    before_action :set_appsignal_namespace
    before_action :do_not_cache

    layout 'admin'

    def index
    end

    def admin_request?
      true
    end

    private

    def set_appsignal_namespace
      Appsignal.set_namespace("admin")
    end
  end
end
