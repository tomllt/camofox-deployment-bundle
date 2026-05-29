# CamoFox Offline Bundle

这是一个离线分发包，用于在目标机器上部署：

- `camofox-browser`
- `camofox-mcp`

## 目录结构

- `docker-compose.yml`：离线部署用 Compose 文件
- `.env.example`：环境变量模板
- `images/`：离线镜像 tar 包
- `scripts/install.sh`：导入镜像并初始化环境
- `scripts/start.sh`：启动服务
- `scripts/stop.sh`：停止服务
- `scripts/status.sh`：查看服务与健康状态
- `checksums.txt`：镜像与文件校验信息
- `manifest.txt`：打包时的镜像信息

## 目标机器要求

- Docker 29+ 或兼容版本
- Docker Compose v2
- Bash

## 使用步骤

1. 解压部署包到任意目录。
2. 进入解压后的目录。
3. 执行：

```bash
bash scripts/install.sh
```

4. 编辑 `.env`，设置 `CAMOFOX_HTTP_API_KEY`。
5. 启动服务：

```bash
bash scripts/start.sh
```

6. 查看状态：

```bash
bash scripts/status.sh
```

## 服务访问

- MCP HTTP endpoint: `http://127.0.0.1:3100/mcp`
- 请求头：`Authorization: Bearer <你的 CAMOFOX_HTTP_API_KEY>`

## 说明

- `camofox-browser` 不对宿主机暴露端口，只允许 `camofox-mcp` 容器内访问。
- 浏览器数据保存在命名 volume `camofox_profiles`。
- `CAMOFOX_AUTH_MODE=disabled` 仅适用于受信任的私有 Docker 网络。
