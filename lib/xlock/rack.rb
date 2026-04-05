# frozen_string_literal: true

module XLock
  # Rack middleware for x-lock bot protection.
  #
  # Usage:
  #   use XLock::Rack,
  #     site_key: ENV["XLOCK_SITE_KEY"],
  #     protected_paths: ["/api/auth"]
  class Rack
    def initialize(app, **options)
      @app = app
      @site_key = options[:site_key] || ENV["XLOCK_SITE_KEY"]
      @api_url = options[:api_url] || XLock::API_URL
      @fail_open = options.fetch(:fail_open, true)
      @protected_paths = options[:protected_paths] || []
    end

    def call(env)
      request = ::Rack::Request.new(env)

      unless @site_key && request.post? && matches?(request.path)
        return @app.call(env)
      end

      token = env["HTTP_X_LOCK"]
      unless token
        return [403, { "Content-Type" => "application/json" },
                ['{"error":"Blocked by x-lock: missing token"}']]
      end

      result = XLock.verify(token: token, site_key: @site_key, path: request.path, api_url: @api_url)

      if result.blocked
        return [403, { "Content-Type" => "application/json" },
                [{ error: "Blocked by x-lock", reason: result.reason }.to_json]]
      end

      if result.error && !@fail_open
        return [403, { "Content-Type" => "application/json" },
                ['{"error":"x-lock verification failed"}']]
      end

      @app.call(env)
    end

    private

    def matches?(path)
      return true if @protected_paths.empty?
      @protected_paths.any? { |p| path.start_with?(p) }
    end
  end
end
