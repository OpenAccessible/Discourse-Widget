# frozen_string_literal: true

require "uri"

module ::OpenAccessible
  PLUGIN_NAME = "discourse-open-accessible"

  def self.upstream_base
    raw = SiteSetting.open_accessible_api_base.to_s.strip
    raw = "https://api.openaccessible.com" if raw.empty?
    uri = URI.parse(raw)
    return if !uri.is_a?(URI::HTTP) || uri.host.blank?
    return if uri.host.match?(/\A169\.254\./) || uri.host == "0.0.0.0"

    origin = "#{uri.scheme}://#{uri.host}"
    origin = "#{origin}:#{uri.port}" unless [80, 443].include?(uri.port)
    path = uri.path.to_s.sub(%r{/[^/]+\.(?:js|php)\z}i, "").sub(%r{/\z}, "")
    "#{origin}#{path}"
  rescue URI::InvalidURIError
    nil
  end

  class Engine < ::Rails::Engine
    engine_name PLUGIN_NAME
    isolate_namespace OpenAccessible
    config.autoload_paths << File.join(config.root, "lib")
  end
end
