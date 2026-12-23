module Admin
  class AccessDenied < RuntimeError; end

  class AdminController < ApplicationController
    include Authentication, FlashI18n, FlashRender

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

    protected

    # Resetting the session doesn't log out an admin user because Authlogic
    # also persists the login in the admin_user_credentials cookie, so destroy
    # the user session as well and send them to the login page.
    def handle_unverified_request
      current_session.destroy if current_session
      super
      redirect_to admin_login_url, alert: :invalid_authenticity_token
    end

    private

    def set_appsignal_namespace
      Appsignal.set_namespace("admin")
    end
  end
end
