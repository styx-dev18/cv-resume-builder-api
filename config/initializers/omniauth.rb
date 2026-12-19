# devise_for :users, skip: :all means Devise never mounts its own
# /users/auth/* routes — point OmniAuth's Rack middleware at our
# hand-rolled Api::V1 auth namespace instead.
OmniAuth.config.path_prefix = "/api/v1/auth"

# In production the frontend proxies /api/* to this app from its own domain
# (Netlify), so the refresh-token cookie is first-party. The provider callback
# must come back through that same proxy - otherwise the OAuth `state` session
# and the refresh cookie end up on the API's own domain - so build the
# redirect_uri from the public origin instead of the proxied request's Host.
# Unset locally, where OmniAuth's request-based default is correct.
if ENV["OMNIAUTH_FULL_HOST"].present?
  OmniAuth.config.full_host = ENV["OMNIAUTH_FULL_HOST"]
end

# The frontend triggers the request phase via a plain <a href> browser
# navigation (GET), not a POST carrying a Rails CSRF token. The installed
# omniauth-rails_csrf_protection gem defaults to POST-only for the request
# phase (mitigating login-CSRF per CVE-2015-9284); this restores GET.
# Risk is limited here since this flow only authenticates (it never links
# a provider to an already-signed-in account), and the callback itself is
# protected by OmniAuth's own session-backed `state` param.
OmniAuth.config.allowed_request_methods = [ :get ]
OmniAuth.config.silence_get_warning = true

Rails.application.config.to_prepare do
  OmniAuth.config.on_failure = Api::V1::OmniauthCallbacksController.action(:failure)
end
