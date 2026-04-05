# frozen_string_literal: true

require "net/http"
require "json"
require "uri"
require "ostruct"

module XLock
  API_URL = ENV.fetch("XLOCK_API_URL", "https://api.x-lock.dev")

  # Verify an x-lock token against the API.
  #
  # @param token [String] the x-lock token from the client
  # @param site_key [String] your site key
  # @param path [String] the request path being protected
  # @param api_url [String] override the API endpoint
  # @return [OpenStruct] with :blocked (Boolean), :reason (String|nil), :error (String|nil)
  def self.verify(token:, site_key:, path: "/", api_url: API_URL)
    if token.start_with?("v3.")
      session_id = token.split(".")[1]
      uri = URI("#{api_url}/v3/session/enforce")
      body = { sessionId: session_id, siteKey: site_key, path: path }
    else
      uri = URI("#{api_url}/v1/enforce")
      body = { token: token, siteKey: site_key, path: path }
    end

    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = uri.scheme == "https"
    http.open_timeout = 5
    http.read_timeout = 5

    req = Net::HTTP::Post.new(uri, "Content-Type" => "application/json")
    req.body = body.to_json

    res = http.request(req)

    if res.code == "403"
      data = JSON.parse(res.body) rescue {}
      OpenStruct.new(blocked: true, reason: data["reason"], error: nil)
    elsif res.is_a?(Net::HTTPSuccess)
      OpenStruct.new(blocked: false, reason: nil, error: nil)
    else
      OpenStruct.new(blocked: false, reason: nil, error: "Unexpected status #{res.code}")
    end
  rescue => e
    OpenStruct.new(blocked: false, reason: nil, error: e.message)
  end
end
