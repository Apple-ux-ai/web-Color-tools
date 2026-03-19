# Stage 1: 构建前端
FROM node:20-alpine AS builder

# 仅做 Web 构建，不下载 Electron 大包，避免超时/断连
ENV ELECTRON_SKIP_BINARY_DOWNLOAD=1

WORKDIR /app

COPY package.json package-lock.json ./
# 国内服务器用镜像，减少 socket hang up
RUN npm config set registry https://registry.npmmirror.com
RUN npm ci

COPY . .
RUN npm run build

# Stage 2: 用 Nginx 提供静态资源
FROM nginx:alpine

COPY --from=builder /app/dist /usr/share/nginx/html
EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
