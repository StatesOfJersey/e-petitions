require 'rails_helper'

RSpec.describe LoginController, type: :controller do
  before do
    request.env["REMOTE_ADDR"] = "0.0.0.0"
  end

  context "when the site is not protected" do
    before do
      Site.instance.update!(protected: false)
    end

    describe "GET /login" do
      it "redirects to the home page" do
        get :new
        expect(response).to redirect_to("https://petitions.gov.je/")
      end
    end

    describe "POST /login" do
      it "redirects to the home page" do
        post :create, params: { login_form: { username: "username", password: "password" } }
        expect(response).to redirect_to("https://petitions.gov.je/")
      end

      it "doesn't set the login cookie" do
        post :create, params: { login_form: { username: "username", password: "password" } }
        expect(cookies[:login]).to be_nil
      end
    end
  end

  context "when the site is protected" do
    before do
      Site.instance.update!(protected: true, username: "username", password: "password")
    end

    describe "GET /login" do
      it "renders the login form" do
        get :new
        expect(response).to have_http_status(200)
        expect(response).to render_template("login/new")
      end

      it "isn't cached" do
        get :new
        expect(response.headers["Cache-Control"]).to eq("no-store")
      end

      context "and the site is disabled" do
        before do
          Site.instance.update!(enabled: false)
        end

        it "renders the login form" do
          get :new
          expect(response).to have_http_status(200)
          expect(response).to render_template("login/new")
        end
      end

      context "and the user is already logged in" do
        before do
          cookies[:login] = Site.login_digest
        end

        it "redirects to the home page" do
          get :new
          expect(response).to redirect_to("https://petitions.gov.je/")
        end
      end
    end

    describe "POST /login" do
      context "with valid credentials" do
        before do
          post :create, params: { login_form: { username: " username ", password: "password" } }
        end

        it "sets the login cookie" do
          expect(cookies[:login]).to eq(Site.login_digest)
        end

        it "makes the login cookie HTTP only" do
          expect(response.headers["Set-Cookie"]).to include(a_string_matching(/\Alogin=.*; httponly/i))
        end

        it "redirects to the home page" do
          expect(response).to redirect_to("https://petitions.gov.je/")
        end
      end

      context "with an invalid password" do
        before do
          post :create, params: { login_form: { username: "username", password: "wrong" } }
        end

        it "doesn't set the login cookie" do
          expect(cookies[:login]).to be_nil
        end

        it "re-renders the login form" do
          expect(response).to have_http_status(200)
          expect(response).to render_template("login/new")
        end

        it "adds an error to the username" do
          expect(assigns[:login].errors[:username]).to include("Username/password not recognised")
        end
      end

      context "with missing credentials" do
        before do
          post :create, params: { login_form: { username: "", password: "" } }
        end

        it "doesn't set the login cookie" do
          expect(cookies[:login]).to be_nil
        end

        it "adds errors to the username and password" do
          expect(assigns[:login].errors[:username]).to include("Username must be completed")
          expect(assigns[:login].errors[:password]).to include("Password must be completed")
        end
      end
    end

    describe "GET /logout" do
      before do
        cookies[:login] = Site.login_digest
        get :destroy
      end

      it "deletes the login cookie" do
        expect(cookies[:login]).to be_nil
      end

      it "redirects to the login page" do
        expect(response).to redirect_to("https://petitions.gov.je/login")
      end
    end
  end
end
