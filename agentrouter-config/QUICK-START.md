# 🚀 AgentRouter 快速开始指南

## 一分钟快速使用

### 1️⃣ 启用 AgentRouter 配置

```bash
source /home/agentrouter-config/setup-env.sh
```

### 2️⃣ 进入项目目录并启动

```bash
cd /path/to/your/project
claude
```

### 3️⃣ 使用完毕后清除配置

```bash
source /home/agentrouter-config/clear-env.sh
```

---

## 📋 常用命令速查表

| 操作 | 命令 |
|------|------|
| 启用 AgentRouter | `source /home/agentrouter-config/setup-env.sh` |
| 清除配置 | `source /home/agentrouter-config/clear-env.sh` |
| 测试配置 | `bash /home/agentrouter-config/test-config.sh` |
| 查看详细文档 | `cat /home/agentrouter-config/README.md` |
| 启动 Claude Code | `claude` |
| 检查环境变量 | `echo $ANTHROPIC_BASE_URL` |

---

## 💡 推荐使用方式（添加别名）

在 `~/.bashrc` 文件末尾添加：

```bash
# AgentRouter 快捷命令
alias agentrouter-on='source /home/agentrouter-config/setup-env.sh'
alias agentrouter-off='source /home/agentrouter-config/clear-env.sh'
alias agentrouter-test='bash /home/agentrouter-config/test-config.sh'
```

重新加载配置：
```bash
source ~/.bashrc
```

然后就可以使用简短命令了：
```bash
agentrouter-on      # 启用
agentrouter-off     # 关闭
agentrouter-test    # 测试
```

---

## ⚡ 实际使用示例

### 示例 1：开发一个新项目

```bash
# 启用 AgentRouter
source /home/agentrouter-config/setup-env.sh

# 创建并进入项目目录
mkdir -p ~/my-new-project
cd ~/my-new-project

# 启动 Claude Code
claude

# 在 Claude Code 中输入：
# "帮我创建一个简单的 Python Web API，使用 FastAPI 框架"
```

### 示例 2：为现有项目添加功能

```bash
# 启用 AgentRouter
source /home/agentrouter-config/setup-env.sh

# 进入现有项目
cd ~/existing-project

# 启动 Claude Code
claude

# 在 Claude Code 中输入：
# "帮我为这个项目添加用户认证功能"
```

### 示例 3：切换到其他中转代理

```bash
# 清除 AgentRouter 配置
source /home/agentrouter-config/clear-env.sh

# 加载其他代理配置（如果有）
source ~/other-proxy/setup.sh
```

---

## 🔍 故障排查

### 问题：环境变量未生效
**解决方案**：确保使用 `source` 命令而不是直接执行脚本
```bash
# ❌ 错误方式
./setup-env.sh

# ✅ 正确方式
source /home/agentrouter-config/setup-env.sh
```

### 问题：Claude Code 提示认证失败
**解决方案**：
1. 检查 API Key 是否正确
2. 验证网络连接是否正常
3. 确认 API Key 在 AgentRouter 控制台是否有效

```bash
# 检查配置
echo "Base URL: $ANTHROPIC_BASE_URL"
echo "API Key: ${ANTHROPIC_API_KEY:0:10}..."
```

### 问题：与其他代理冲突
**解决方案**：使用清除脚本切换配置
```bash
# 先清除当前配置
source /home/agentrouter-config/clear-env.sh

# 再加载新配置
source /home/agentrouter-config/setup-env.sh
```

---

## 📞 需要帮助？

- 📖 查看完整文档：`cat /home/agentrouter-config/README.md`
- 🧪 运行配置测试：`bash /home/agentrouter-config/test-config.sh`
- 🌐 访问 AgentRouter 官方文档：https://docs.agentrouter.org/
- 🎮 加入 Discord 社区：https://discord.gg/agentrouter

---

**提示**：这个配置是独立的，不会影响服务器上的其他中转代理配置。您可以安心使用！

