require 'rails_helper'

RSpec.describe "site protection", type: :request do
  before do
    Site.instance.update!(protected: true, username: "username", password: "password")
  end

  let(:headers) { { "REMOTE_ADDR" => "192.168.1.128" } }

  it "redirects page requests to the login page" do
    get "/petitions", headers: headers
    expect(response).to redirect_to("https://petitions.gov.je/login")
  end

  it "responds to JSON requests with 403 Forbidden" do
    get "/petitions.json", headers: headers
    expect(response).to have_http_status(:forbidden)
  end

  it "doesn't require login for manifest.json" do
    get "/manifest.json", headers: headers
    expect(response).to have_http_status(:ok)
  end

  it "doesn't require login for browserconfig.xml" do
    get "/browserconfig.xml", headers: headers
    expect(response).to have_http_status(:ok)
  end

  it "allows access after logging in without an authenticity token", csrf: true do
    post "/login", params: { login_form: { username: "username", password: "password" } }, headers: headers
    expect(response).to redirect_to("https://petitions.gov.je/")

    get "/petitions", headers: headers
    expect(response).to have_http_status(:ok)
  end
end
