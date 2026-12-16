require "rails_helper"

RSpec.describe "Api::V1::Users", type: :request do
  describe "GET /api/v1/users/:id" do
    let(:user) { create(:user) }

    it "returns the user" do
      get "/api/v1/users/#{user.id}", headers: auth_headers_for(user)

      expect(response).to have_http_status(:ok)
      expect(json_body["id"]).to eq(user.id)
      expect(json_body["email"]).to eq(user.email)
    end

    it "serializes exactly id, name, email and an iso8601 created_at" do
      get "/api/v1/users/#{user.id}", headers: auth_headers_for(user)

      expect(json_body).to eq(
        "id" => user.id,
        "name" => user.name,
        "email" => user.email,
        "created_at" => user.created_at.iso8601
      )
    end

    it "returns a structured 404 for an unknown id" do
      get "/api/v1/users/999999", headers: auth_headers_for(user)

      expect(response).to have_http_status(:not_found)
      expect(json_body["error"]["code"]).to eq("not_found")
    end
  end
end
