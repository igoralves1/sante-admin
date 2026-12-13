#!/bin/sh
# Se API_UPSTREAM estiver definido (ex.: http://api:8000), o nginx repassa as rotas da API.
# Sem ele (produção com load balancer), nada é gerado e o load balancer faz o repasse.
set -eu

ARQ=/etc/nginx/conf.d/api-proxy.inc
rm -f "$ARQ"
[ -z "${API_UPSTREAM:-}" ] && exit 0

UP="${API_UPSTREAM%/}"
cat > "$ARQ" <<EOF
location ~ ^/(api/|openapi\.json\$|docs|redoc) {
    proxy_pass $UP;
    proxy_http_version 1.1;
    proxy_set_header Host \$host;
    proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto \$scheme;
    proxy_read_timeout 120s;
    client_max_body_size 20m;
}
EOF
echo "40-api-proxy: repassando a API para $UP"
