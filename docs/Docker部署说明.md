# 色彩工坊 Web 端 - Docker 部署说明

从零开始，按顺序做即可。

---

## 一、在服务器上安装 Docker

你的服务器是 **Ubuntu**（宝塔），用宝塔装最省事。

### 方法 1：用宝塔装（推荐）

1. 登录 **宝塔面板**
2. 左侧点 **软件商店**
3. 搜索 **Docker** 或 **Docker 管理器**
4. 点击 **安装**，等安装完成
5. 安装好后，在 **软件商店 → 已安装** 里能看到 Docker，点 **设置** 可查看状态

### 方法 2：用命令行装

SSH 连上服务器，或打开宝塔的 **终端**，执行：

```bash
# 安装 Docker
curl -fsSL https://get.docker.com | sh

# 启动 Docker，并设置开机自启
systemctl start docker
systemctl enable docker

# 确认安装成功（能看到版本号就行）
docker --version
```

---

## 二、把项目放到服务器上

任选一种方式。

### 方式 A：用 Git（项目在 GitHub/Gitee 时）

```bash
# 进入一个你放网站的目录，例如
cd /www/wwwroot

# 克隆项目（把下面的地址换成你的仓库地址）
git clone https://github.com/你的用户名/web-Color-tools.git
cd web-Color-tools
```

### 方式 B：本机打包上传（推荐不会 Git 时用）

**第 1 步：在本机打包**

任选一种方式：

- **推荐：一键打包**  
  在项目根目录打开 PowerShell，执行：
  ```powershell
  npm run pack
  ```
  或直接执行：`.\scripts\pack-for-docker.ps1`  
  会在项目根目录生成 **color-tools-deploy.zip**。

- **手动打包**  
  按 **docs/打包清单.md** 里的清单，只选中「必须包含」和「若有则一并打包」的项，右键「发送到 → 压缩文件」，命名为 **color-tools-deploy.zip**。不要带 `node_modules`、`dist`、`dist_portable`。

**第 2 步：在宝塔里上传并解压**

1. 宝塔左侧点 **「文件」**（不是 Docker 里的「仓库」）。
2. 进入 `/www/wwwroot/`，点 **新建目录**，名字填 `color-tools`，确定。
3. 点进 **color-tools** 目录，点 **上传**，选你本机的 **color-tools-deploy.zip**，上传。
4. 上传完成后，在列表里找到 **color-tools-deploy.zip**，右键选 **解压**（或选中后上方点「解压」），解压到当前目录。
5. 解压后确认：当前目录里能看到 **Dockerfile**、**docker-compose.yml**、**package.json**、**src** 等（若都在一个子文件夹里，把子文件夹里的内容移到当前目录，保证 Dockerfile 和 docker-compose.yml 就在 `/www/wwwroot/color-tools/` 下）。

**第 3 步：用终端构建并运行**

1. 宝塔左侧点 **「终端」**（或 SSH 连到服务器）。
2. 执行：
   ```bash
   cd /www/wwwroot/color-tools
   docker compose build
   docker compose up -d
   ```
3. 再执行 `docker ps`，能看到 **color-tools** 且状态为 **Up** 即成功。
4. 宝塔 **安全** 里放行 **9999** 端口，浏览器访问：**http://你的服务器IP:9999**。

---

## 三、构建并运行（就 3 条命令）

在**服务器**上，进入**项目根目录**（有 `Dockerfile` 和 `docker-compose.yml` 的那一层），执行：

```bash
# 1. 构建镜像（第一次或代码更新后执行，需要几分钟）
docker compose build

# 2. 后台运行，并把 9999 端口对外
docker compose up -d

# 3. 看是否在运行（能看到 color-tools 且状态是 Up 就行）
docker ps
```

执行完后，在浏览器访问：**http://你的服务器IP:9999**  
例如：`http://111.229.158.50:9999`

---

## 四、放行 9999 端口

否则外网访问会“无法连接”。

1. **宝塔防火墙**：宝塔面板 → **安全** → 添加端口 **9999**，放行
2. **云服务器安全组**：如果是阿里云/腾讯云等，到控制台 **安全组** 里添加入站规则：**TCP**，端口 **9999**，来源 `0.0.0.0/0`

---

## 五、常用命令（以后用得到）

| 想做的事         | 命令 |
|------------------|------|
| 停止网站         | `docker compose down` |
| 重新启动         | `docker compose up -d` |
| 代码更新后重新部署 | `docker compose build` 然后 `docker compose up -d`（或先 `down` 再 `up -d`） |
| 看运行日志       | `docker compose logs -f` |

---

## 六、可能遇到的问题

**1. 执行 `docker compose` 提示命令不存在**

先试：`docker-compose`（中间有横杠）。  
若也没有，可安装：`apt install docker-compose-plugin` 或通过宝塔的 Docker 管理器操作。

**2. 构建时报错 permission denied 或 Cannot connect to Docker**

在命令前加 `sudo`，例如：`sudo docker compose build`  
或先执行：`sudo usermod -aG docker $USER`，然后**重新登录** SSH 再试。

**3. 访问 IP:9999 一直打不开**

- 确认 `docker ps` 里容器是 **Up**
- 确认宝塔和云安全组都放了 **9999**
- 本机可先试：`curl http://127.0.0.1:9999`，能返回网页说明容器正常，再排查防火墙

---

按 **一 → 二 → 三 → 四** 做一遍，就可以用 Docker 部署好并访问了。
