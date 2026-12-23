require 'rails_helper'

RSpec.describe "CSRF protection", type: :request, csrf: true do
  let(:user_attributes) do
    {
      first_name: "System",
      last_name: "Administrator",
      email: "admin@petitions.gov.je",
      password: "L3tme1n!",
      password_confirmation: "L3tme1n!"
    }
  end

  let(:login_params) do
    { email: "admin@petitions.gov.je", password: "L3tme1n!" }
  end

  def authenticity_token
    response.body[/name="authenticity_token" value="([^"]+)"/, 1]
  end

  context "on the moderation site" do
    before do
      FactoryBot.create(:sysadmin_user, user_attributes)

      host! "moderate.petitions.gov.je"
      https!

      get "/admin/login"
    end

    def login
      post "/admin/user_sessions", params: { admin_user_session: login_params, authenticity_token: authenticity_token }
      expect(response).to redirect_to("https://moderate.petitions.gov.je/admin")
    end

    context "when a new session is created" do
      it "resets the csrf token" do
        expect { login }.to change { session[:_csrf_token] }
      end
    end

    context "when a session is destroyed" do
      it "resets the csrf token" do
        login
        get "/admin"

        expect {
          get "/admin/logout"
        }.to change { session[:_csrf_token] }
      end
    end

    context "when a session is stale" do
      it "resets the csrf token" do
        Site.instance.update!(login_timeout: 600)

        travel_to 5.minutes.ago do
          login
        end

        get "/admin"
        expect(response).to be_successful

        travel_to 15.minutes.from_now do
          expect {
            get "/admin"
            expect(response).to redirect_to("https://moderate.petitions.gov.je/admin/login")
          }.to change { session[:_csrf_token] }
        end
      end
    end

    context "when a logged in user submits a form without a valid token" do
      before { login }

      it "logs out the user rather than only resetting the session" do
        post "/admin/tags", params: { tag: { name: "Forged" }, authenticity_token: "invalid" }

        expect(response).to redirect_to("https://moderate.petitions.gov.je/admin/login")
        expect(flash[:alert]).to eq("Your session couldn't be verified, please log in again")
        expect(Tag.where(name: "Forged")).not_to exist

        get "/admin"
        expect(response).to redirect_to("https://moderate.petitions.gov.je/admin/login")
      end

      it "invalidates the admin_user_credentials cookie" do
        credentials = cookies["admin_user_credentials"]
        post "/admin/tags", params: { tag: { name: "Forged" } }

        reset!
        host! "moderate.petitions.gov.je"
        https!
        cookies["admin_user_credentials"] = credentials

        get "/admin"
        expect(response).to redirect_to("https://moderate.petitions.gov.je/admin/login")
      end

      it "doesn't log out the user when the token is valid" do
        get "/admin/tags/new"
        post "/admin/tags", params: { tag: { name: "Valid" }, authenticity_token: authenticity_token }

        expect(response).to redirect_to("https://moderate.petitions.gov.je/admin/tags")
        expect(Tag.where(name: "Valid")).to exist
      end

      it "raises an error for the delayed job interface" do
        expect {
          put "/admin/delayed/jobs/1/queue"
        }.to raise_error(ActionController::InvalidAuthenticityToken)
      end
    end

    it "makes the admin_user_credentials cookie SameSite=Lax" do
      login

      cookie = Array(response.headers["Set-Cookie"]).find { |c| c.start_with?("admin_user_credentials=") }
      expect(cookie).to match(/; samesite=lax/i)
    end
  end

  context "on the public site" do
    before do
      host! "petitions.gov.je"
      https!
    end

    it "resets the session rather than raising an error when the token doesn't match" do
      post "/feedback", params: { feedback: { comment: "Hello", email: "" }, authenticity_token: "invalid" }
      expect(response).to redirect_to("https://petitions.gov.je/feedback/thanks")
    end
  end
end
