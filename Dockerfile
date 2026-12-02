# syntax=docker/dockerfile:1

# 阶段 1：pnpm + vite 构建
FROM node:20-alpine AS builder
WORKDIR /app

# 关键改动：用 npm 直接装 pnpm，版本要与 lockfile 对齐
RUN npm install -g pnpm@9

COPY package.json pnpm-lock.yaml ./
RUN pnpm install --frozen-lockfile
COPY . .
RUN pnpm build

# 阶段 2：仅保留静态产物，交给 Nginx
FROM nginx:1.27-alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=builder /app/dist /usr/share/nginx/html
EXPOSE 80
