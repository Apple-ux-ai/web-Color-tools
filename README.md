# 色彩工坊 Web

一套在浏览器里使用的色彩工具。可以查传统色、从图片提取颜色、转换色值，也可以检查配色的对比度。本仓库还保留了 Electron 入口；下面的启动和部署步骤针对 Web 版。

## 能做什么

- **传统色与参考表**：浏览中国色、日本色，以及 RGB、CMYK 和 Web 安全色参考。
- **拾色**：从图片中选取颜色；屏幕拾色需要浏览器支持 `EyeDropper`，在本机或 HTTPS 页面使用。
- **配色与处理**：转换色值、混色、生成中间色与互补色、查看渐变和管理色板。
- **颜色检查**：检查前景和背景的对比度，模拟色觉差异，或将颜色和图片转为灰度。

## 本地开发

建议使用 Node.js 20（与 Docker 构建环境一致）和 npm。在仓库根目录执行：

```bash
npm ci
npm run dev
```

打开 <http://localhost:5177>。该端口为固定端口；如已被占用，先停止占用它的服务。

```bash
npm test         # 运行 Vitest 测试
npm run build    # 构建静态文件，输出到 dist/
npm run preview  # 在本地预览构建结果
```

## Docker 部署

安装 Docker 和 Compose 插件后，在仓库根目录执行：

```bash
docker compose up -d --build
docker compose ps
```

默认访问 <http://localhost:9999>。镜像用 Node.js 构建前端，再由 Nginx 提供静态文件。停止服务用 `docker compose down`。部署到公网时，建议通过 HTTPS 反向代理访问，不要直接开放容器映射端口。

## 目录与文档

| 路径 | 用途 |
| --- | --- |
| `src/modules/` | 拾色、颜色计算、查询和传统色等工具页面 |
| `src/i18n/` | 本地化资源 |
| `electron/` | 桌面端入口及相关代码 |
| `docs/` | 使用手册、部署和打包文档 |

- [Docker 部署说明](docs/Docker部署说明.md)
- [部署打包清单](docs/打包清单.md)
