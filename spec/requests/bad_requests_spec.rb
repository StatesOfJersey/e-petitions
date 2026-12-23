require 'rails_helper'

RSpec.describe "bad requests", type: :request, show_exceptions: true, csrf: false do
  context "with forged forwarding headers" do
    it "returns 404 for an admin route spoofing the moderation host with X-Forwarded-Host" do
      get "/admin/login", headers: { "X-Forwarded-Host" => "moderate.petitions.gov.je" }
      expect(response.status).to eq 404
    end

    it "returns 404 for an admin route spoofing the moderation host with Forwarded" do
      get "/admin/login", headers: { "Forwarded" => "host=moderate.petitions.gov.je" }
      expect(response.status).to eq 404
    end

    it "returns 200 for a public route with a spoofed X-Forwarded-Host" do
      get "/petitions", headers: { "X-Forwarded-Host" => "evil.example.com" }
      expect(response.status).to eq 200
    end

    it "returns 200 for a Forwarded header that disagrees with X-Forwarded-For" do
      get "/petitions", headers: { "Forwarded" => "for=1.2.3.4", "X-Forwarded-For" => "5.6.7.8" }
      expect(response.status).to eq 200
    end
  end

  context "when signing a petition" do
    let!(:petition) { FactoryBot.create(:open_petition) }

    it "returns 400 when confirming a signature with parameters that are not a hash" do
      post "/petitions/#{petition.id}/signatures/new", params: { signature: "invalid" }
      expect(response.status).to eq 400
    end

    it "returns 400 when creating a signature with parameters that are not a hash" do
      post "/petitions/#{petition.id}/signatures", params: { signature: "invalid" }
      expect(response.status).to eq 400
    end
  end

  context "when sponsoring a petition" do
    let!(:petition) { FactoryBot.create(:pending_petition) }

    it "returns 400 when confirming a sponsor signature with parameters that are not a hash" do
      post "/petitions/#{petition.id}/sponsors/new", params: { token: petition.sponsor_token, signature: "invalid" }
      expect(response.status).to eq 400
    end

    it "returns 400 when creating a sponsor signature with parameters that are not a hash" do
      post "/petitions/#{petition.id}/sponsors", params: { token: petition.sponsor_token, signature: "invalid" }
      expect(response.status).to eq 400
    end
  end

  context "when sending feedback" do
    it "returns 400 when sending feedback with parameters that are not a hash" do
      post "/feedback", params: { feedback: "invalid" }
      expect(response.status).to eq 400
    end
  end
end
