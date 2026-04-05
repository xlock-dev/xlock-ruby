# frozen_string_literal: true

require_relative "lib/xlock/version"

Gem::Specification.new do |spec|
  spec.name          = "xlock"
  spec.version       = XLock::VERSION
  spec.authors       = ["x-lock"]
  spec.email         = ["support@x-lock.cloud"]

  spec.summary       = "x-lock bot protection middleware for Ruby"
  spec.description   = "Server-side token verification and Rack/Rails middleware for x-lock bot protection."
  spec.homepage      = "https://x-lock.cloud"
  spec.license       = "MIT"

  spec.required_ruby_version = ">= 2.7"

  spec.metadata = {
    "homepage_uri"    => spec.homepage,
    "source_code_uri" => "https://github.com/x-lock/xlock-ruby"
  }

  spec.files = Dir.chdir(__dir__) do
    Dir["{lib}/**/*", "LICENSE", "README.md"]
  end

  spec.require_paths = ["lib"]
end
