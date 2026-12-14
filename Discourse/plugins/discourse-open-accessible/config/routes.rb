# frozen_string_literal: true

OpenAccessible::Engine.routes.draw do
  get "/site" => "proxy#site"
  post "/translate" => "proxy#translate"
  get "/dictionary" => "proxy#dictionary"
end

Discourse::Application.routes.append { mount ::OpenAccessible::Engine, at: "/open-accessible" }
