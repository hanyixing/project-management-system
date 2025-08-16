# 项目管理系统部署文档

## 项目概述

本项目是一个基于 Spring Boot + Vue 3 的项目管理系统，采用前后端分离架构，支持一体化部署。

## 技术栈

### 后端
- Java 17+
- Spring Boot 3.x
- Spring Security
- MyBatis Plus
- SQLite 数据库
- Maven 构建工具

### 前端
- Vue 3
- TypeScript
- Element Plus UI 组件库
- Vite 构建工具
- Pinia 状态管理

## 环境要求

### 开发环境
- Node.js 18+ (推荐 20.x)
- Java 17+
- Maven 3.8+
- Git

### 生产环境
- Java 17+ 运行时环境
- 至少 512MB 内存
- 至少 1GB 磁盘空间

## 开发环境搭建

### 1. 克隆项目
```bash
git clone <repository-url>
cd pm
```

### 2. 安装前端依赖
```bash
cd frontend
npm install
```

### 3. 安装后端依赖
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

## 构建部署

### 一体化部署（推荐）

项目支持将前端构建产物集成到后端 JAR 包中，实现单一服务部署。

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
java -jar pm-backend-1.0.0.jar
```

访问地址：
- 前端应用：http://localhost:8080
- API 接口：http://localhost:8080/api/*
- API 文档：http://localhost:8080/swagger-ui.html

### 分离部署

#### 1. 构建前端
```bash
cd frontend
npm run build
```

#### 2. 部署前端到 Web 服务器
将 `frontend/dist` 目录内容部署到 Nginx、Apache 等 Web 服务器。

#### 3. 构建并运行后端
```bash
cd backend
mvn clean package -DskipTests
java -jar target/pm-backend-1.0.0.jar
```

## 配置说明

### 后端配置 (application.yml)

```yaml
server:
  port: 8080
  # 注意：一体化部署时不要设置 context-path
  # servlet:
  #   context-path: /api

spring:
  datasource:
    url: jdbc:sqlite:database/pm.db
    driver-class-name: org.sqlite.JDBC
  
  # 静态资源配置（一体化部署必需）
  web:
    resources:
      static-locations: classpath:/static/
  mvc:
    static-path-pattern: /**

  # JWT 配置
  jwt:
    secret: your-secret-key
    expiration: 86400000
```

### 前端配置 (vite.config.ts)

```typescript
export default defineConfig({
  // 开发环境代理配置
  server: {
    proxy: {
      '/api': {
        target: 'http://localhost:8080',
        changeOrigin: true
      }
    }
  },
  
  // 生产环境构建配置
  build: {
    outDir: 'dist',
    assetsDir: 'assets'
  }
})
```

## 数据库初始化

系统使用 SQLite 数据库，首次启动时会自动创建数据库文件和初始化数据。

数据库文件位置：`backend/database/pm.db`

初始管理员账号：
- 用户名：admin
- 密码：admin123

## 生产环境部署

### Docker 部署（推荐）

1. 创建 Dockerfile：
```dockerfile
FROM openjdk:17-jre-slim

WORKDIR /app

COPY backend/target/pm-backend-1.0.0.jar app.jar
COPY backend/database ./database

EXPOSE 8080

CMD ["java", "-jar", "app.jar"]
```

2. 构建和运行：
```bash
# 构建镜像
docker build -t pm-system .

# 运行容器
docker run -d -p 8080:8080 -v $(pwd)/data:/app/database pm-system
```

### 传统部署

1. 将构建好的 JAR 包上传到服务器
2. 创建启动脚本：

```bash
#!/bin/bash
# start.sh

JAR_FILE="pm-backend-1.0.0.jar"
PID_FILE="app.pid"

case "$1" in
  start)
    echo "Starting application..."
    nohup java -jar $JAR_FILE > app.log 2>&1 &
    echo $! > $PID_FILE
    echo "Application started with PID $(cat $PID_FILE)"
    ;;
  stop)
    if [ -f $PID_FILE ]; then
      PID=$(cat $PID_FILE)
      kill $PID
      rm $PID_FILE
      echo "Application stopped"
    else
      echo "Application is not running"
    fi
    ;;
  restart)
    $0 stop
    sleep 2
    $0 start
    ;;
  *)
    echo "Usage: $0 {start|stop|restart}"
    exit 1
    ;;
esac
```

3. 启动服务：
```bash
chmod +x start.sh
./start.sh start
```

## 反向代理配置

### Nginx 配置示例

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
    
    # 静态资源缓存
    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg)$ {
        proxy_pass http://localhost:8080;
        expires 1y;
        add_header Cache-Control "public, immutable";
    }
}
```

## 监控和日志

### 应用日志
- 日志文件：`backend/logs/pm-backend.log`
- 日志级别：可在 `application.yml` 中配置

### 健康检查
- 健康检查端点：http://localhost:8080/actuator/health
- 应用信息：http://localhost:8080/actuator/info

## 故障排除

### 常见问题

1. **端口占用**
   ```bash
   # 查看端口占用
   netstat -ano | findstr :8080
   # 或使用 lsof (Linux/macOS)
   lsof -i :8080
   ```

2. **数据库文件权限**
   确保应用有读写数据库文件的权限：
   ```bash
   chmod 755 backend/database
   chmod 644 backend/database/pm.db
   ```

3. **内存不足**
   调整 JVM 内存参数：
   ```bash
   java -Xms256m -Xmx512m -jar pm-backend-1.0.0.jar
   ```

4. **前端资源 404**
   检查静态资源配置，确保 `application.yml` 中没有设置 `context-path`。

### 日志分析

查看应用启动日志：
```bash
tail -f backend/logs/pm-backend.log
```

## 性能优化

### JVM 调优
```bash
java -server \
     -Xms512m -Xmx1g \
     -XX:+UseG1GC \
     -XX:MaxGCPauseMillis=200 \
     -jar pm-backend-1.0.0.jar
```

### 数据库优化
- 定期清理日志表
- 为常用查询字段添加索引
- 配置连接池参数

## 安全建议

1. **修改默认密码**：首次部署后立即修改管理员密码
2. **JWT 密钥**：生产环境使用强密钥
3. **HTTPS**：生产环境启用 HTTPS
4. **防火墙**：只开放必要端口
5. **定期备份**：定期备份数据库文件

## 备份和恢复

### 数据备份
```bash
# 备份数据库
cp backend/database/pm.db backup/pm-$(date +%Y%m%d).db

# 备份配置文件
cp backend/src/main/resources/application.yml backup/
```

### 数据恢复
```bash
# 停止应用
./start.sh stop

# 恢复数据库
cp backup/pm-20240101.db backend/database/pm.db

# 启动应用
./start.sh start
```

## 版本更新

1. 备份当前版本和数据
2. 停止应用服务
3. 替换 JAR 文件
4. 检查配置文件变更
5. 启动新版本
6. 验证功能正常

---

如有问题，请查看项目文档或联系开发团队。