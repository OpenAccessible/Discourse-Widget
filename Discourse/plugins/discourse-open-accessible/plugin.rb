# frozen_string_literal: true

# name: discourse-open-accessible
# about: Adds the Open Accessible widget to Discourse in English, Spanish, French, German, and Korean.
# version: 1.0.0
# authors: Open Accessible
# url: https://openaccessible.com
# required_version: 3.3.0

require_relative "lib/open_accessible/engine"

enabled_site_setting :open_accessible_enabled

register_asset "stylesheets/open-accessible.scss"

extend_content_security_policy(
  style_src: ["https://fonts.googleapis.com"],
  font_src: ["https://fonts.gstatic.com"],
)
