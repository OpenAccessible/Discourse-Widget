# frozen_string_literal: true

require "cgi"
require "json"
require "net/http"
require "uri"

class OpenAccessible::ProxyController < ::ApplicationController
  requires_plugin OpenAccessible::PLUGIN_NAME

  skip_before_action :check_xhr,
                     :preload_json,
                     :verify_authenticity_token,
                     :redirect_to_login_if_required,
                     raise: false

  before_action :ensure_forum_origin
  before_action :ensure_member_when_required

  def site
    return if rate_limited?("site", 60, 1.minute)

    token = SiteSetting.open_accessible_site_token.to_s.strip
    if token.blank?
      render json: { ok: false }
      return
    end
    unless valid_token?(token)
      render json: { ok: false, error: "Invalid token" }, status: 422
      return
    end

    forward(:get, "/site.php?token=#{CGI.escape(token)}")
  end

  def dictionary
    return if rate_limited?("dictionary", 60, 1.minute)

    word = params[:word].to_s.strip
    if word.blank? || word.length > 80 || word.match?(/[\u0000-\u001F\u007F]/)
      render json: { ok: false, error: "Invalid word" }, status: 422
      return
    end

    forward(:get, "/dictionary.php?word=#{CGI.escape(word)}")
  end

  def translate
    return if rate_limited?("translate", 200, 10.minutes)

    raw = request.raw_post.to_s
    if raw.bytesize > 12_000
      render json: { ok: false, error: "Text is too long" }, status: 413
      return
    end

    payload = JSON.parse(raw)
    text = payload["q"].to_s
    target = payload["tl"].to_s
    source = payload["sl"].presence || "auto"
    unless text.present? && valid_lang?(target) && valid_lang?(source)
      render json: { ok: false, error: "Invalid translation request" }, status: 422
      return
    end

    body = JSON.generate("q" => text[0, 4500], "tl" => target, "sl" => source)
    forward(:post, "/translate.php", body)
  rescue JSON::ParserError
    render json: { ok: false, error: "Invalid translation request" }, status: 422
  end

  private

  def ensure_forum_origin
    source = request.headers["Origin"].presence || request.referer
    if source.blank?
      render json: { ok: false, error: "Forbidden" }, status: 403
      return
    end

    uri = URI.parse(source)
    return if uri.host == request.host

    render json: { ok: false, error: "Forbidden" }, status: 403
  rescue URI::InvalidURIError
    render json: { ok: false, error: "Forbidden" }, status: 403
  end

  def ensure_member_when_required
    return if !SiteSetting.login_required || current_user

    render json: { ok: false, error: "Login required" }, status: 403
  end

  def rate_limited?(bucket, max, period)
    RateLimiter.new(nil, "oa-#{bucket}-#{request.remote_ip}", max, period).performed!
    false
  rescue RateLimiter::LimitExceeded
    render json: { ok: false, error: "Too many requests" }, status: 429
    true
  rescue StandardError
    render json: { ok: false, error: "Unavailable" }, status: 503
    true
  end

  def valid_token?(token)
    token.length <= 200 && !token.match?(/[\s"'<>]/)
  end

  def valid_lang?(code)
    code.match?(/\A[a-zA-Z]{2,8}(?:-[a-zA-Z0-9]{2,8})?\z/)
  end

  def forward(method, path, body = nil)
    base = OpenAccessible.upstream_base
    if base.blank?
      render json: { ok: false, error: "Open Accessible API is not configured" }, status: 503
      return
    end

    uri = URI.parse("#{base}#{path}")
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = uri.scheme == "https"
    http.open_timeout = 4
    http.read_timeout = 12

    req = method == :post ? Net::HTTP::Post.new(uri) : Net::HTTP::Get.new(uri)
    req["Accept"] = "application/json"
    req["User-Agent"] = "Discourse-Open-Accessible"
    if body
      req.body = body
      req["Content-Type"] = "application/json"
    end

    res = http.request(req)
    payload = res.body.to_s.byteslice(0, 200_000).scrub
    status = res.code.to_i
    status = 502 unless status.between?(200, 599)
    render plain: payload, status: status, content_type: "application/json; charset=utf-8"
  rescue StandardError => e
    Rails.logger.warn("Open Accessible upstream failed: #{e.class}: #{e.message}")
    render json: { ok: false, error: "Translation service unreachable" }, status: 502
  end
end
