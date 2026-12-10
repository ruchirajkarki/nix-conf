# DevOps track, stage 4: web servers, reverse proxies, TLS termination, load balancing.
# Sources (as of 2026-12): nginx docs https://nginx.org/en/docs/ (ngx_http_core_module,
# ngx_http_proxy_module, ngx_http_upstream_module, ngx_http_ssl_module),
# nginx beginner's guide https://nginx.org/en/docs/beginners_guide.html ,
# Caddy docs https://caddyserver.com/docs/ (Caddyfile, reverse_proxy, automatic HTTPS)
{
  pkgs,
  tomlPack,
  ...
}:
tomlPack ./. {
  sharedLib = ../_shared/devops-lib.sh;
  labInputs = with pkgs; [nginx caddy python3 curl openssl];
}
