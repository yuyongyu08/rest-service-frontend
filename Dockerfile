# syntax=docker/dockerfile:1

# 阶段 1：pnpm + vite 构建
FROM node:22-alpine AS builder
WORKDIR /app
RUN npm install -g pnpm@11.25.0

COPY package.json pnpm-lock.yaml pnpm-workspace.yaml .npmrc ./
RUN pnpm install --frozen-lockfile
COPY . .
RUN pnpm build

# 阶段 2：仅保留静态产物，交给 Nginx
FROM nginx:1.27-alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=builder /app/dist /usr/share/nginx/html
EXPOSE 80
