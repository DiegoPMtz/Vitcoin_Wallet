require 'rails_helper'

RSpec.describe "Api::Addresses", type: :request do
  describe "GET /api/addresses/:address" do
    it "returns 404 if address has not a valid format" do
      get "/api/addresses/79bdef77f82fd8ef65cca1141dcd8d34d9f9"
      expect(response).to have_http_status(:not_found)
    end

    it "returns data in 0 if address does not exist" do
      get "/api/addresses/cb4f7bed8de053c5f8879b76833879af6be260d73aed53437121c78894779974"
      expect(response).to have_http_status(:ok)
      response = JSON.parse(response.body)
      expect(response["address"]).to eq("cb4f7bed8de053c5f8879b76833879af6be260d73aed53437121c78894779974")
      expect(response["incoming_transactions"]).to eq(0)
      expect(response["outcoming_transactions"]).to eq(0)
      expect(response["balance"]).to eq(0)
    end

    it "returns data if address exists" do
      get "/api/addresses/79bdef77f82fd8ef65cca1141dcd8d34d9f9f0eab9da299eb0eb6476ca9481af"
      expect(response).to have_http_status(:ok)
      response = JSON.parse(response.body)
      expect(response["address"]).to eq("79bdef77f82fd8ef65cca1141dcd8d34d9f9f0eab9da299eb0eb6476ca9481af")
      expect(response["incoming_transactions"]).to be 1
      expect(response["outcoming_transactions"]).to be 2
      expect(response["balance"]).to be 0.124512
    end
  end
end
