# syntax=docker/dockerfile:1

# ---------- Stage 1: 构建前端 ----------
FROM node:20-alpine AS frontend-build
WORKDIR /app/frontend
# 先拷贝依赖描述以利用缓存层
COPY frontend/package*.json ./
RUN npm install
# 拷贝源码并构建
COPY frontend/ ./
RUN npm run build

# ---------- Stage 2: 构建后端（并打包前端静态资源） ----------
FROM maven:3.9-eclipse-temurin-8 AS backend-build
WORKDIR /app/backend
# 先拷贝 pom 以利用依赖缓存层
COPY backend/pom.xml ./
RUN mvn -B -q dependency:go-offline
# 拷贝后端源码
COPY backend/src ./src
# 将前端构建产物放入后端静态资源目录（一体化部署）
COPY --from=frontend-build /app/frontend/dist ./src/main/resources/static
# 打包（构建元数据由 spring-boot build-info / git-commit-id 自动写入）
RUN mvn -B -q clean package -DskipTests

# ---------- Stage 3: 运行时镜像 ----------
FROM eclipse-temurin:8-jre-alpine AS runtime
WORKDIR /app

# 以非 root 用户运行，并预创建数据/日志目录
RUN addgroup -S app && adduser -S app -G app \
    && mkdir -p /app/database /app/logs \
    && chown -R app:app /app

# 拷贝可执行 JAR
COPY --from=backend-build /app/backend/target/pm-backend-1.0.0.jar app.jar
RUN chown app:app /app/app.jar

USER app

# 运行时可调参数（可被 docker run -e / compose 覆盖）
ENV JAVA_OPTS="-server -Xms256m -Xmx512m -XX:+UseG1GC -XX:MaxGCPauseMillis=200" \
    SPRING_PROFILES_ACTIVE=prod \
    SERVER_PORT=8080

EXPOSE 8080

# 健康检查（依赖 Actuator /actuator/health；alpine 自带 busybox wget）
HEALTHCHECK --interval=30s --timeout=5s --start-period=40s --retries=3 \
    CMD wget -q -O /dev/null "http://127.0.0.1:${SERVER_PORT}/actuator/health" || exit 1

ENTRYPOINT ["sh", "-c", "java $JAVA_OPTS -Dserver.port=$SERVER_PORT -jar app.jar"]
