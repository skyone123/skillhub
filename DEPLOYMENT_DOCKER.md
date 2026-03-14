# SkillHub Docker 部署指南

本文档详细介绍如何将 SkillHub 项目与 Gitea 一起打包并部署到 Docker 容器中。

## 系统架构

```
┌─────────────────────────────────────────────────────────────┐
│                      SkillHub System                        │
│                                                             │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐         │
│  │   SkillHub  │  │    Gitea    │  │    MySQL    │         │
│  │    App      │  │   (Git)     │  │  (Database) │         │
│  │  :28000     │  │  :3000      │  │   :3306     │         │
│  └──────┬──────┘  └──────┬──────┘  └──────┬──────┘         │
│         │                │                │                 │
│         └────────────────┴────────────────┘                 │
│                          │                                   │
│                    Docker Network                           │
└─────────────────────────────────────────────────────────────┘
```

## 快速开始

### 1. 启动所有服务

```bash
# 进入项目目录
cd /root/ss

# 复制环境变量配置（首次运行）
cp .env.docker .env

# 启动所有服务（MySQL + Gitea + SkillHub）
docker-compose up -d
```

### 2. 访问服务

| 服务 | 地址 | 说明 |
|------|------|------|
| SkillHub Web | http://localhost:28000 | 技能插件管理界面 |
| Gitea | http://localhost:3000 | Git 仓库服务 |

### 3. 登录账号

- **SkillHub 账号**:
  - 用户名: `admin001`
  - 密码: `admin_key_001`

- **Gitea 账号** (首次访问时创建):
  - 访问 http://localhost:3000
  - 按提示创建管理员账号

## 详细部署步骤

### 步骤 1: 环境准备

确保已安装 Docker 和 Docker Compose:

```bash
# 检查 Docker 版本
docker --version
docker-compose --version
```

如果未安装，请参考 [Docker 官方文档](https://docs.docker.com/get-docker/) 安装。

### 步骤 2: 配置环境变量

```bash
# 复制示例配置
cp .env.docker .env

# 编辑配置（可选）
nano .env
```

主要配置项说明:

| 变量 | 默认值 | 说明 |
|------|--------|------|
| ADMIN_USERNAME | admin001 | SkillHub 管理员用户名 |
| ADMIN_PASSWORD | admin_key_001 | SkillHub 管理员密码 |
| DB_HOST | mysql | MySQL 主机名 |
| DB_PORT | 3306 | MySQL 端口 |
| DB_USER | root | MySQL 用户名 |
| DB_PASSWORD | root | MySQL 密码 |
| DB_DATABASE | skills123 | 数据库名 |
| GITEA_REPO_URL | http://gitea:3000/admin/skills__hub.git | Gitea 仓库地址 |
| GITEA_TOKEN | - | Gitea API Token (需要手动配置) |
| GITEA_PUSH_INTERVAL | 30 | Gitea 推送间隔(秒) |

### 步骤 3: 启动服务

```bash
# 启动所有服务
docker-compose up -d

# 查看服务状态
docker-compose ps

# 查看日志
docker-compose logs -f skillhub
```

### 步骤 4: 配置 Gitea (可选)

如果需要启用 Gitea 集成功能:

1. 访问 http://localhost:3000
2. 首次访问会显示 Gitea 初始化页面，按提示配置:
   - 数据库类型选择 MySQL
   - 主机: `mysql:3306`
   - 用户: `root`
   - 密码: `root`
   - 数据库名: `gitea`
3. 创建管理员账号
4. 创建 API Token:
   - 登录后点击右上角头像 → 设置
   - 左侧菜单选择 "应用" → "管理 OAuth2 应用程序"
   - 或者创建 Personal Access Token
5. 将 Token 填入 `.env` 文件的 `GITEA_TOKEN`

### 步骤 5: 验证部署

```bash
# 检查服务健康状态
curl http://localhost:28000/
curl http://localhost:3000/

# 检查 MySQL 连接
docker-compose exec skillhub python check_mysql.py
```

## 常用操作

### 查看日志

```bash
# 查看所有服务日志
docker-compose logs -f

# 查看特定服务日志
docker-compose logs -f skillhub
docker-compose logs -f gitea
docker-compose logs -f mysql
```

### 重启服务

```bash
# 重启所有服务
docker-compose restart

# 重启特定服务
docker-compose restart skillhub
```

### 停止服务

```bash
# 停止服务（保留数据）
docker-compose down

# 停止服务并删除数据卷
docker-compose down -v
```

### 数据持久化

数据存储在 Docker 卷中:

| 卷名 | 说明 |
|------|------|
| mysql_data | MySQL 数据库数据 |
| gitea_data | Gitea 仓库和配置数据 |

### 重新构建镜像

```bash
# 重新构建 SkillHub 镜像
docker-compose build skillhub

# 重新启动
docker-compose up -d
```

## 离线部署

如果需要在无网络环境下部署:

### 1. 导出镜像

```bash
# 构建并导出所有镜像
mkdir -p docker-images

docker save skillhub-app:latest | gzip > docker-images/skillhub-app.tar.gz
docker save gitea/gitea:latest | gzip > docker-images/gitea.tar.gz
docker save mysql:8.0 | gzip > docker-images/mysql.tar.gz
```

### 2. 导入镜像

```bash
# 在目标服务器上导入
docker load < docker-images/skillhub-app.tar.gz
docker load < docker-images/gitea.tar.gz
docker load < docker-images/mysql.tar.gz
```

### 3. 启动服务

```bash
# 复制项目文件和 .env 配置到目标服务器
docker-compose up -d
```

## 故障排查

### 服务无法启动

```bash
# 检查日志
docker-compose logs mysql
docker-compose logs gitea
docker-compose logs skillhub
```

### 数据库连接失败

```bash
# 检查 MySQL 是否就绪
docker-compose exec mysql mysqladmin ping -h localhost -u root -proot

# 检查数据库
docker-compose exec mysql mysql -u root -proot -e "SHOW DATABASES;"
```

### Gitea 无法连接数据库

- 确认 MySQL 已经创建 `gitea` 数据库
- 检查 `GITEA__database__HOST=mysql:3306` 配置
- 查看 Gitea 日志: `docker-compose logs gitea`

### 端口冲突

如果 28000、3000、3306 端口被占用，修改 `docker-compose.yml`:

```yaml
ports:
  - "28001:28000"  # 改为 28001
  - "3001:3000"    # 改为 3001
```

## 目录结构

```
/root/ss/
├── docker-compose.yml    # Docker Compose 配置
├── Dockerfile            # SkillHub 应用镜像
├── .env.docker           # 环境变量示例
├── init/                 # MySQL 初始化脚本
│   └── 01-init-gitea.sql
├── docker-images/        # 离线镜像存储目录
├── plugins/              # 技能插件存储目录
├── data/                 # 应用数据目录
└── logs/                 # 日志目录
```

## 相关文档

- [README.md](./README.md) - 项目使用说明
- [CLAUDE.md](./CLAUDE.md) - 开发指南
- [docker-compose.yml](./docker-compose.yml) - Docker 配置源码
