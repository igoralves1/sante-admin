# Front do Santé Admin: build com Node e site estático servido por nginx sem root.
# Em produção (ECS Fargate) o load balancer manda /api, /openapi.json, /docs e /redoc para a API
# e o resto para este container. Sem load balancer, defina API_UPSTREAM para o nginx repassar.

# ---------- build ----------
FROM node:22-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY . .
# só para API em outro domínio; vazio = mesmo endereço do site (/api)
ARG VITE_API_URL=""
ENV VITE_API_URL=$VITE_API_URL
RUN npm run build

# ---------- site ----------
FROM nginxinc/nginx-unprivileged:1.27-alpine
ENV TZ=America/Maceio \
    API_UPSTREAM=""
COPY docker/nginx.conf /etc/nginx/conf.d/default.conf
COPY docker/seguranca.inc /etc/nginx/seguranca.inc
COPY --chmod=755 docker/40-api-proxy.sh /docker-entrypoint.d/40-api-proxy.sh
COPY --from=build /app/dist /usr/share/nginx/html

EXPOSE 8080
HEALTHCHECK --interval=15s --timeout=3s --start-period=5s \
  CMD wget -q -O /dev/null http://127.0.0.1:8080/healthz || exit 1
