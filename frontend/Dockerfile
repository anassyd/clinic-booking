# Web image: builds the React app and serves it with nginx; /api and /up go to the php-fpm container "app".

FROM node:22-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --legacy-peer-deps --no-audit --no-fund
COPY . .
# Leave VITE_API_URL empty: the API is served from the same origin (/api/v1)
ARG VITE_API_URL=
ARG VITE_SHOW_DEMO=false
ENV VITE_API_URL=$VITE_API_URL VITE_SHOW_DEMO=$VITE_SHOW_DEMO
RUN npm run build

FROM nginx:1.27-alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html
EXPOSE 80
HEALTHCHECK --interval=30s --timeout=5s --retries=3 CMD wget -qO- http://127.0.0.1/up >/dev/null || exit 1
