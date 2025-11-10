# Claude Code Router (CCR) - 服务管理指南

## 📋 项目简介

Claude Code Router 是一个智能的 AI 模型路由服务，可以将请求转发到不同的 AI 服务提供商（如 OpenRouter、SiliconFlow 等）。它提供了统一的 API 接口，让你可以方便地管理和使用多个 AI 模型。

### 核心功能

- 🚀 统一的 AI 模型访问接口
- 🔀 智能路由到不同的 AI 服务提供商
- 📊 Web UI 配置界面
- 💻 代码分析界面
- 📝 详细的日志记录
- 🔧 灵活的配置管理

## 🏗️ 项目架构

```
claude-code-router/
├── config/
│   └── env.sh              # 环境变量配置文件（包含API密钥）
├── config.json             # 主配置文件
├── logs/
│   ├── ccr.log            # 服务运行日志
│   └── ccr.pid            # 进程ID文件
├── scripts/
│   ├── process_manager.sh # 进程管理脚本
│   └── cursor_integration.py
├── start.sh               # 服务启动脚本（主入口）
└── 快速参考.md            # 快速参考文档
```

## 🚀 快速开始

### 环境要求

- **Node.js**: v20 或更高版本
- **Python**: 3.9 或更高版本
- **系统**: Linux (推荐)

### 启动服务

```bash
# 启动服务
bash start.sh start

# 查看服务状态
bash start.sh status

# 停止服务
bash start.sh stop

# 重启服务
bash start.sh restart

# 查看日志
bash start.sh logs

# 实时监控日志
bash start.sh tail

# 运行健康检查
bash start.sh check
```

### 访问界面

#### 🌐 公网访问（推荐）

**当前服务已配置为公网访问模式**，可以直接通过公网 IP 访问：

```
http://8.148.70.18:3456/ui/
```

**访问说明**：
- ✅ 服务监听：`0.0.0.0:3456`（所有网络接口）
- ✅ 公网 IP：`8.148.70.18`
- ✅ 内网 IP：`172.16.81.220`
- 🔐 API 密钥：见 `config.json` 中的 `APIKEY` 字段

#### 🏠 本地访问

**内网访问地址**：
```
http://172.16.81.220:3456/ui/
```

#### 💻 Web UI 配置界面
```bash
bash start.sh ui
```
然后在浏览器中访问上述地址之一。

#### 🖥️ 代码分析界面
```bash
bash start.sh code
```

#### 🔒 SSH 端口转发访问（备用方案）
如果公网访问不可用，可以通过 SSH 端口转发访问：

```powershell
# 在 PowerShell 中执行
ssh -L 3456:127.0.0.1:3456 root@8.148.70.18

# 然后在浏览器中打开
http://localhost:3456/ui/
```

## ⚙️ 配置说明

### 环境变量配置 (config/env.sh)

环境变量文件包含敏感信息，如 API 密钥：

```bash
# CCR 配置文件路径
export CCR_CONFIG_PATH=/home/ai-config-manager/claude-code-router/config.json

# API 密钥
export ANTHROPIC_API_KEY=你的密钥
export OPENROUTER_API_KEY=你的密钥
```

### 主配置文件 (config.json)

主配置文件定义了服务的运行参数和路由规则：

```json
{
  "LOG": true,                    // 是否启用日志
  "LOG_LEVEL": "debug",          // 日志级别
  "HOST": "0.0.0.0",            // 监听地址
  "PORT": 3456,                  // 监听端口
  "APIKEY": "你的API密钥",       // API访问密钥
  "Providers": [                 // AI服务提供商配置
    {
      "name": "openrouter",
      "api_base_url": "https://openrouter.ai/api/v1/chat/completions",
      "api_key": "你的密钥",
      "models": [
        "anthropic/claude-sonnet-4",
        "anthropic/claude-opus-4.1"
      ]
    }
  ],
  "Router": {                    // 路由规则
    "default": "siliconflow,moonshotai/Kimi-K2-Instruct",
    "think": "siliconflow,moonshotai/Kimi-K2-Instruct"
  }
}
```

#### 配置参数详解

| 参数 | 说明 | 默认值 |
|------|------|--------|
| `LOG` | 是否启用日志记录 | `true` |
| `LOG_LEVEL` | 日志级别 (debug/info/warn/error) | `"debug"` |
| `HOST` | 服务监听地址 | `"0.0.0.0"` |
| `PORT` | 服务监听端口 | `3456` |
| `APIKEY` | API 访问密钥 | 必填 |
| `API_TIMEOUT_MS` | API 请求超时时间（毫秒） | `"600000"` |
| `Providers` | AI 服务提供商列表 | 必填 |
| `Router` | 路由规则配置 | 必填 |

## 🔧 运维管理

### 服务状态检查

```bash
# 查看详细状态
bash start.sh status

# 输出示例：
=== CCR 进程状态 ===
运行中的CCR进程:
2548152 node /usr/lib/node_modules/@musistudio/claude-code-router/dist/cli.js start

=== 端口状态 ===
tcp   0.0.0.0:3456   LISTEN   2548152/node

=== 最近日志 ===
✅ Service is already running in the background.
```

### 健康检查

```bash
bash start.sh check
```

健康检查会验证：
1. ✅ Node.js 版本是否符合要求（>= v20）
2. ✅ 服务进程是否运行
3. ✅ 端口 3456 是否正在监听
4. ✅ API 是否正常响应
5. ✅ 配置文件 JSON 格式是否正确
6. ✅ 日志文件是否存在

### 日志管理

```bash
# 查看最近的日志
bash start.sh logs

# 实时监控日志
bash start.sh tail

# 查看完整日志文件
cat logs/ccr.log
```

## 🐛 常见问题与解决方案

### 问题1: 服务启动失败 "CCR服务启动失败"

**症状**：
- 执行 `bash start.sh restart` 时提示 "CCR服务启动失败"
- 端口 3456 已被占用
- 进程状态显示没有 CCR 进程运行，但端口已监听

**原因**：
- CCR 服务实际已在运行，但 PID 文件丢失
- 进程管理脚本无法识别正在运行的进程

**解决方案**：

1. **检查是否真的有进程在运行**：
```bash
netstat -tlnp | grep 3456
# 或
ss -tlnp | grep 3456
```

2. **查看进程详情**：
```bash
ps aux | grep "claude-code-router"
```

3. **如果服务已在运行，恢复 PID 文件**：
```bash
# 获取进程 PID（假设是 2548152）
echo "2548152" > /home/ai-config-manager/claude-code-router/logs/ccr.pid
```

4. **验证修复**：
```bash
bash start.sh status
```

**预防措施**：
- 已优化 `process_manager.sh` 脚本，增强进程识别能力
- 现在可以识别多种形式的 CCR 进程：
  - `ccr start` (直接命令)
  - `npx ccr start` (npx 方式)
  - `node .../claude-code-router/dist/cli.js start` (实际 Node 进程)

### 问题2: 端口被占用

**症状**：
```
Error: listen EADDRINUSE: address already in use :::3456
```

**解决方案**：

1. **查看占用端口的进程**：
```bash
lsof -i :3456
```

2. **停止旧进程**：
```bash
bash start.sh stop
```

3. **如果无法正常停止，强制结束**：
```bash
kill -9 进程ID
```

### 问题3: API 请求失败

**症状**：
- 请求返回错误
- 日志中显示 API 密钥错误

**解决方案**：

1. **检查环境变量**：
```bash
echo $ANTHROPIC_API_KEY
echo $OPENROUTER_API_KEY
```

2. **检查配置文件**：
```bash
cat config.json | grep api_key
```

3. **验证 API 密钥是否有效**：
```bash
curl -X POST https://openrouter.ai/api/v1/chat/completions \
  -H "Authorization: Bearer 你的密钥" \
  -H "Content-Type: application/json" \
  -d '{"model":"anthropic/claude-sonnet-4","messages":[{"role":"user","content":"test"}]}'
```

### 问题4: Node.js 版本过低

**症状**：
```
❌ Node.js 版本过低，需要 v20+
```

**解决方案**：

1. **使用 nvm 安装新版本**：
```bash
# 安装 nvm
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.0/install.sh | bash

# 安装 Node.js v20
nvm install 20
nvm use 20
nvm alias default 20
```

2. **验证版本**：
```bash
node --version
```

## 📝 开发与维护

### 脚本说明

#### start.sh (主启动脚本)
- **作用**：服务管理的主入口，提供友好的命令行界面
- **功能**：启动、停止、重启、状态查看、日志查看、健康检查等
- **使用**：`bash start.sh [命令]`

#### scripts/process_manager.sh (进程管理脚本)
- **作用**：底层进程管理，处理实际的进程启动、停止和监控
- **功能**：
  - 智能进程检测（支持多种进程形式）
  - 防止重复启动
  - 优雅停止和强制停止
  - PID 文件管理
- **使用**：被 `start.sh` 调用，一般不直接使用

#### config/env.sh (环境配置脚本)
- **作用**：集中管理环境变量和 API 密钥
- **安全**：包含敏感信息，不应提交到版本控制
- **功能**：
  - 设置 API 密钥
  - 配置 Python 版本
  - 设置配置文件路径

### 文件权限

确保脚本有执行权限：

```bash
chmod +x start.sh
chmod +x scripts/process_manager.sh
chmod +x config/env.sh
```

### 日志位置

- **服务日志**：`logs/ccr.log`
- **进程 PID**：`logs/ccr.pid`
- **配置备份**：自动创建在 `config.json.backup-日期时间` 格式

## 🔐 安全建议

⚠️ **重要提示**：当前服务已配置为公网访问模式，请务必遵守以下安全建议！

### 1. 保护 API 密钥
   - ❌ **不要**将 `config.json` 提交到公开的版本控制仓库
   - ❌ **不要**在公开场合分享 API 密钥
   - ✅ 定期更换 API 密钥（建议每月更换）
   - ✅ 使用强密钥（至少32位随机字符）

### 2. 网络安全（公网访问）

   **云服务商安全组配置**：
   - 🔒 **限制访问源 IP**：不要使用 `0.0.0.0/0`，仅允许信任的 IP 访问
     - 阿里云：ECS 控制台 → 安全组 → 入站规则 → 修改 3456 端口的授权对象
     - 腾讯云：云服务器 → 安全组 → 入站规则 → 编辑规则
     - AWS：EC2 → Security Groups → Inbound rules → 修改 Source

   **系统防火墙配置**：
   ```bash
   # 仅允许特定IP访问（推荐）
   firewall-cmd --permanent --add-rich-rule='rule family="ipv4" source address="你的IP" port protocol="tcp" port="3456" accept'
   firewall-cmd --reload
   ```

   **考虑使用 HTTPS**：
   - 配置 nginx 反向代理
   - 申请 SSL 证书（Let's Encrypt 免费）
   - 启用 HTTPS 加密通信

### 3. 访问控制
   - ✅ 确保 `config.json` 中设置了强 `APIKEY`
   - ✅ 定期检查访问日志 `logs/ccr.log`
   - ✅ 监控异常访问行为
   - ✅ 限制登录失败次数

### 4. 数据安全
   - 📝 定期备份配置文件
   - 🗑️ 及时清理旧日志文件
   - 🔍 审查配置变更历史

### 5. 监控告警
   ```bash
   # 定期检查异常访问（可加入 crontab）
   */30 * * * * grep "401\|403\|500" /home/ai-config-manager/claude-code-router/logs/ccr.log | tail -20 | mail -s "CCR异常访问" your@email.com
   ```

## 🎯 最佳实践

1. **启动前检查**：
   ```bash
   bash start.sh check
   ```

2. **定期查看日志**：
   ```bash
   bash start.sh logs
   ```

3. **配置修改后重启**：
   ```bash
   bash start.sh restart
   ```

4. **使用健康检查确认运行状态**：
   ```bash
   bash start.sh check
   ```

5. **备份配置文件**：
   ```bash
   cp config.json config.json.backup-$(date +%Y%m%d)
   ```

## 📊 监控建议

### 基础监控

```bash
# 定期检查服务状态（可加入 crontab）
*/5 * * * * cd /home/ai-config-manager/claude-code-router && bash start.sh check > /tmp/ccr-health.log 2>&1
```

### 日志轮转

建议设置日志轮转防止日志文件过大：

```bash
# 创建 logrotate 配置
sudo cat > /etc/logrotate.d/ccr << EOF
/home/ai-config-manager/claude-code-router/logs/ccr.log {
    daily
    rotate 7
    compress
    missingok
    notifempty
    copytruncate
}
EOF
```

## 🔄 更新日志

### 2025-11-10

#### 公网访问配置（最新）
- ✅ **配置公网访问**：服务现已支持通过公网 IP 访问
  - 公网访问地址：`http://8.148.70.18:3456/ui/`
  - 内网访问地址：`http://172.16.81.220:3456/ui/`
  - 服务监听：`0.0.0.0:3456`（所有网络接口）
  - 系统防火墙：已开放 3456/tcp 端口
  - 安全性增强：添加详细的安全配置指南

#### 问题排查与修复
- ✅ **修复进程识别问题**：优化 `process_manager.sh` 的 `get_ccr_processes()` 函数
  - 现在可以识别 `node .../claude-code-router/dist/cli.js start` 形式的进程
  - 支持 `ccr start`、`npx ccr start` 和直接运行的 Node 进程
  - 解决了"服务启动失败"但实际已运行的问题
- ✅ **增加 PID 文件恢复机制**：当 PID 文件丢失时可以手动恢复

#### 文档完善
- ✅ **完善文档**：创建详细的 README.md，包含完整的使用说明和故障排除指南
- ✅ **更新访问说明**：添加公网访问、内网访问和 SSH 隧道访问的详细说明
- ✅ **增强安全指南**：添加公网访问模式下的安全配置和最佳实践

## 📞 技术支持

### 常用命令速查

| 操作 | 命令 |
|------|------|
| 启动服务 | `bash start.sh start` |
| 停止服务 | `bash start.sh stop` |
| 重启服务 | `bash start.sh restart` |
| 查看状态 | `bash start.sh status` |
| 查看日志 | `bash start.sh logs` |
| 实时日志 | `bash start.sh tail` |
| 打开 Web UI | `bash start.sh ui` |
| 代码分析 | `bash start.sh code` |
| 健康检查 | `bash start.sh check` |
| 帮助信息 | `bash start.sh help` |

### 问题排查流程

1. **检查服务状态**：`bash start.sh status`
2. **查看最近日志**：`bash start.sh logs`
3. **运行健康检查**：`bash start.sh check`
4. **验证配置文件**：`python3 -m json.tool config.json`
5. **检查端口占用**：`netstat -tlnp | grep 3456`
6. **查看进程详情**：`ps aux | grep claude-code-router`

---

**版本**: 1.0  
**最后更新**: 2025-11-10  
**维护者**: AI 配置管理团队

