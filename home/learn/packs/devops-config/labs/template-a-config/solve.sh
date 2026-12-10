#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
cat > templates/upstream.conf.j2 <<'J'
upstream app {
{% for b in backends %}
  server {{ b }}:{{ app_port }};
{% endfor %}
}
J
