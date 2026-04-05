# frozen_string_literal: true

module XLock
  # Rails controller concern for x-lock bot protection.
  #
  # Usage:
  #   class ApplicationController < ActionController::Base
  #     include XLock::Rails
  #     protect_with_xlock only: [:create, :login],
  #       site_key: ENV["XLOCK_SITE_KEY"]
  #   end
  module Rails
    def self.included(base)
      base.extend(ClassMethods)
    end

    module ClassMethods
      def protect_with_xlock(**options)
        before_action :enforce_xlock!, **options.except(:site_key, :api_url, :fail_open)

        define_method(:xlock_config) do
          {
            site_key: options[:site_key] || ENV["XLOCK_SITE_KEY"],
            api_url: options[:api_url] || XLock::API_URL,
            fail_open: options.fetch(:fail_open, true)
          }
        end
        private :xlock_config
      end
    end

    private

    def enforce_xlock!
      config = xlock_config
      return unless config[:site_key]

      token = request.headers["x-lock"]
      unless token
        render json: { error: "Blocked by x-lock: missing token" }, status: 403
        return
      end

      result = XLock.verify(
        token: token,
        site_key: config[:site_key],
        path: request.path,
        api_url: config[:api_url]
      )

      if result.blocked
        render json: { error: "Blocked by x-lock", reason: result.reason }, status: 403
        return
      end

      if result.error
        if config[:fail_open]
          ::Rails.logger.error("[x-lock] Enforcement error: #{result.error}") if defined?(::Rails.logger)
        else
          render json: { error: "x-lock verification failed" }, status: 403
        end
      end
    end
  end
end
