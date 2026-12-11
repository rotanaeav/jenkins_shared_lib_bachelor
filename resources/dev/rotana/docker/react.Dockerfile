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
FROM nginx:alpine-slim

COPY --from=builder /app/dist /usr/share/nginx/html

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]