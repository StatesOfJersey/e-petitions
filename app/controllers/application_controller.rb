class ApplicationController < ActionController::Base
  # Public forms don't depend on the session, so reset it rather than raising
  # an error when the token doesn't match. Mobile browsers that are expunged
  # from memory can lose the session cookie but keep the token in the page.
  protect_from_forgery with: :reset_session

  before_action :reload_site
  before_action :service_unavailable, unless: :site_enabled?
  before_action :authenticate, if: :site_protected?
  before_action :redirect_to_url_without_format, if: :unknown_format?

  before_action :set_seen_cookie_message, if: :show_cookie_message?
  helper_method :show_cookie_message?, :public_petition_facets

  def admin_request?
    false
  end

  protected

  def authenticate
    unless authenticated?
      if request.format.html?
        redirect_to login_url
      else
        head :forbidden
      end
    end
  end

  def authenticated?
    ActiveSupport::SecurityUtils.secure_compare(cookies[:login].to_s, Site.login_digest)
  end

  def csv_request?
    request.format.symbol == :csv
  end

  def json_request?
    request.format.symbol == :json
  end

  def unknown_format?
    request.format.nil?
  end

  def url_without_format
    URI.parse(request.original_url).tap do |uri|
      uri.path = File.join(File.dirname(request.path), File.basename(request.path, '.*'))
    end.to_s
  rescue URI::InvalidURIError => e
    home_url
  end

  def redirect_to_url_without_format
    redirect_to url_without_format
  end

  def reload_site
    Site.reload
  end

  def service_unavailable
    unless authenticated?
      raise Site::ServiceUnavailable, "Sorry, the website is temporarily unavailable"
    end
  end

  def site_enabled?
    Site.enabled?
  end

  def site_protected?
    Site.protected? unless request.local?
  end

  def redirect_to_home_page
    redirect_to home_url
  end

  def set_seen_cookie_message
    cookies[:seen_cookie_message] = { value: 'yes', expires: 1.year.from_now, httponly: true }
  end

  def set_cors_headers
    headers['Access-Control-Allow-Origin'] = '*'
    headers['Access-Control-Allow-Methods'] = 'GET'
    headers['Access-Control-Allow-Headers'] = 'Origin, X-Requested-With, Content-Type, Accept'
  end

  def show_cookie_message?
    @show_cookie_message ||= cookies[:seen_cookie_message] != 'yes'
  end

  def public_petition_facets
    I18n.t('public', scope: :"petitions.facets")
  end

  def do_not_cache
    response.headers['Cache-Control'] = 'no-store'
  end

  def ip_blocked?
    !rate_limit.permitted?(request.ip)
  end

  def rate_limit
    @rate_limit ||= RateLimit.first_or_create!
  end

  def raise_routing_error
    raise ActionController::RoutingError, "No route matches #{request.path}"
  end
end
