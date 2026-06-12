# 项目管理系统部署文档

## 项目概述

本项目是一个基于 Spring Boot + Vue 3 的项目管理系统，采用前后端分离架构，支持一体化部署
（前端构建产物集成进后端 JAR 的 `static/`，单一服务对外提供）。

## 技术栈

### 后端
- Java 8 (JDK 1.8)
- Spring Boot 2.6.15
- Spring Security
- MyBatis Plus
- HikariCP 连接池
- SQLite 数据库（连接信息参数化，可切换为任意 JDBC 数据库）
- Spring Boot Actuator（健康检查 + 构建/版本信息）
- Maven 构建工具

### 前端
- Vue 3 + TypeScript
- Element Plus UI 组件库
- Vite 构建工具
- Pinia 状态管理

## 环境要求

### 开发环境
- Node.js 18+ (推荐 20.x)
- Java 8 (JDK 1.8)
- Maven 3.8+
- Git

### 生产环境
- Java 8 运行时环境
- 至少 512MB 内存
- 至少 1GB 磁盘空间

## 开发环境搭建

### 1. 克隆项目
```bash
git clone <repository-url>
cd repo
```

### 2. 安装前端依赖
```bash
cd frontend
npm install
```

### 3. 编译后端
```bash
cd backend
mvn clean install
```

### 4. 启动开发服务

#### 方式一：分别启动前后端
```bash
# 启动后端服务 (端口: 8080)
cd backend
mvn spring-boot:run

# 启动前端开发服务 (端口: 5173)
cd frontend
npm run dev
```

#### 方式二：使用脚本启动
```bash
# Windows
.\scripts\start-all.bat

# Linux/macOS
./scripts/start-all.sh
```

## 配置说明

配置已实现 **环境分离** 与 **参数化**：数据库连接、JWT 密钥等敏感信息不再硬编码，统一通过
环境变量注入，默认值仅用于本地开发。

### 配置文件结构（`backend/src/main/resources`）

- `application.yml`：公共配置，所有连接/密钥均为 `${ENV:默认值}` 形式
- `application-dev.yml`：开发环境（SQLite、打印 SQL、DEBUG 日志、Actuator 全量暴露）
- `application-test.yml`：测试环境（独立测试库、精简日志）
- `application-prod.yml`：生产环境（密钥强制由环境变量提供、更大连接池、响应压缩、Tomcat
  线程调优、优雅停机、文件日志滚动）

通过 `SPRING_PROFILES_ACTIVE` 选择 profile（默认 `dev`）：

```bash
SPRING_PROFILES_ACTIVE=prod java -jar target/pm-backend-1.0.0.jar
# 或
java -jar target/pm-backend-1.0.0.jar --spring.profiles.active=prod
```

### 常用环境变量

| 变量 | 说明 | 默认值 |
| --- | --- | --- |
| `SPRING_PROFILES_ACTIVE` | 运行环境 dev/test/prod | `dev` |
| `SERVER_PORT` | 后端端口 | `8080` |
| `DB_DRIVER` | JDBC 驱动 | `org.sqlite.JDBC` |
| `DB_URL` | 数据库连接串（prod 必填，无默认） | dev: 本地 SQLite |
| `DB_USERNAME` / `DB_PASSWORD` | 数据库账号/密码 | 空 |
| `DB_POOL_MAX` / `DB_POOL_MIN` | HikariCP 连接池上下限 | prod 20 / 5 |
| `JWT_SECRET` | JWT 签名密钥（prod 必填，无默认） | dev 内置默认 |
| `JWT_EXPIRATION` | Token 有效期(ms) | `86400000` |

完整变量见根目录 `.env.example`；前端变量见 `frontend/.env.example`。

### 前端配置 (`vite.config.ts`)

前端通过 `.env.development` / `.env.production` 提供环境变量，关键项：

- `VITE_PORT`：开发服务器端口（默认 `5173`）
- `VITE_API_TARGET`：开发环境后端代理目标（默认 `http://localhost:8080`）
- `VITE_BASE`：静态资源基础路径（默认 `/`）

构建已启用产物优化（vendor 分包、按 mode 控制 sourcemap），并将版本号与构建时间写入
`index.html` 的 `<meta>` 标签，便于追踪与回滚。

## 构建部署

### 一体化部署（推荐）

#### 1. 构建前端并复制到后端
```bash
cd frontend
npm run build:backend
```

#### 2. 构建后端 JAR 包
```bash
cd backend
mvn clean package -DskipTests
```

#### 3. 运行一体化服务
```bash
cd backend/target
SPRING_PROFILES_ACTIVE=prod java -jar pm-backend-1.0.0.jar
```

访问地址：
- 前端应用：http://localhost:8080
- API 接口：http://localhost:8080/api/*
- 健康检查：http://localhost:8080/actuator/health
- 构建信息：http://localhost:8080/actuator/info

### 分离部署

```bash
# 构建前端，部署 frontend/dist 到 Nginx 等 Web 服务器
cd frontend && npm run build

# 构建并运行后端
cd backend && mvn clean package -DskipTests
SPRING_PROFILES_ACTIVE=prod java -jar target/pm-backend-1.0.0.jar
```

## 数据库初始化

系统默认使用 SQLite，首次启动会自动创建数据库文件并初始化数据。
数据库文件位置：`backend/database/pm.db`（容器内为 `/app/database/pm.db`）。

初始管理员账号：
- 用户名：admin
- 密码：admin123（首次部署后请立即修改）

## 生产环境部署

### Docker 部署（推荐）

项目根目录已提供多阶段 `Dockerfile`（前端构建 → 后端打包并集成静态资源 → 精简 JRE 运行）、
`.dockerignore` 与 `docker-compose.yml`。

```bash
# 1. 准备环境变量
cp .env.example .env        # 按需修改 JWT_SECRET、DB_URL 等

# 2. 构建并启动（一体化单镜像）
docker compose up -d --build

# 3. 查看状态（含健康检查）
docker compose ps
docker compose logs -f
```

镜像特性：非 root 用户运行、`HEALTHCHECK` 调用 `/actuator/health`、`JAVA_OPTS` 可调、
SQLite 数据通过命名卷持久化。

手动构建运行：

```bash
docker build -t pm-system:1.0.0 .
docker run -d -p 8080:8080 \
  -e SPRING_PROFILES_ACTIVE=prod \
  -e JWT_SECRET=your-strong-secret \
  -e DB_URL=jdbc:sqlite:/app/database/pm.db \
  -v pm-data:/app/database \
  pm-system:1.0.0
```

### 传统部署（systemd / nohup）

```bash
#!/bin/bash
# start.sh
JAR_FILE="pm-backend-1.0.0.jar"
PID_FILE="app.pid"
export SPRING_PROFILES_ACTIVE=prod
export JWT_SECRET="your-strong-secret"

case "$1" in
  start)
    nohup java $JAVA_OPTS -jar $JAR_FILE > app.log 2>&1 &
    echo $! > $PID_FILE
    echo "Application started with PID $(cat $PID_FILE)"
    ;;
  stop)
    [ -f $PID_FILE ] && kill "$(cat $PID_FILE)" && rm $PID_FILE && echo "Stopped"
    ;;
  restart) $0 stop; sleep 2; $0 start ;;
  *) echo "Usage: $0 {start|stop|restart}"; exit 1 ;;
esac
```

## 反向代理配置（Nginx 示例）

```nginx
server {
    listen 80;
    server_name your-domain.com;

    location / {
        proxy_pass http://localhost:8080;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg)$ {
        proxy_pass http://localhost:8080;
        expires 1y;
        add_header Cache-Control "public, immutable";
    }
}
```

## 监控和日志

- 应用日志：`backend/logs/pm-backend.log`（生产环境，按大小滚动，可由 `LOG_*` 变量调整）
- 健康检查：http://localhost:8080/actuator/health
- 应用/构建信息：http://localhost:8080/actuator/info（含版本号、构建时间、Git 提交）

## 故障排除

1. **端口占用**
   ```bash
   netstat -ano | findstr :8080   # Windows
   lsof -i :8080                  # Linux/macOS
   ```
2. **数据库文件权限**：确保应用对数据库目录有读写权限。
3. **内存不足**：通过 `JAVA_OPTS` 调整，如 `-Xms256m -Xmx512m`。
4. **生产启动失败提示缺少环境变量**：prod profile 要求 `JWT_SECRET`、`DB_URL` 必须由环境变量提供。
5. **前端资源 404**：检查 `application.yml` 未设置 `context-path`。

## 性能优化

### JVM 调优
```bash
java -server -Xms512m -Xmx1g -XX:+UseG1GC -XX:MaxGCPauseMillis=200 \
     -jar pm-backend-1.0.0.jar
```

### 应用层优化（prod profile 已内置）
- HikariCP 连接池（`DB_POOL_*` 可调）
- HTTP 响应压缩
- Tomcat 线程池/连接数调优（`TOMCAT_*` 可调）
- 优雅停机

## 安全建议

1. **修改默认密码**：首次部署后立即修改管理员密码。
2. **JWT 密钥**：生产环境通过 `JWT_SECRET` 提供强随机密钥（prod 无默认值）。
3. **不提交敏感信息**：`.env` 已被忽略，仅提交 `.env.example`。
4. **HTTPS**：生产环境启用 HTTPS。
5. **定期备份**：定期备份数据库文件。

## 备份和恢复

```bash
# 备份数据库
cp backend/database/pm.db backup/pm-$(date +%Y%m%d).db

# 恢复（停止应用后）
cp backup/pm-20240101.db backend/database/pm.db
```

## 版本更新

1. 备份当前版本与数据
2. 停止应用服务
3. 替换 JAR 文件（版本号见 `/actuator/info`）
4. 检查配置文件/环境变量变更
5. 启动新版本并验证

---

如有问题，请查看项目文档或联系开发团队。
