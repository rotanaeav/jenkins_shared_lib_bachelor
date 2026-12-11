FROM node:alpine AS builder

WORKDIR /app

COPY package*.json ./
RUN npm ci

COPY index.html ./
COPY vite.config.mjs ./
COPY src ./src
COPY public ./public

RUN npm run build

# Stage 2: Production
FROM nginxinc/nginx-unprivileged:alpine-slim

USER root
RUN apk update && apk upgrade --no-cache

COPY --from=builder --chown=101:101 /app/dist /usr/share/nginx/html

USER 101
EXPOSE 8080

CMD ["nginx", "-g", "daemon off;"]