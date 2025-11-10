# AgentRouter 配置说明书

## 📁 目录结构

```
/home/agentrouter-config/
├── setup-env.sh      # 加载 AgentRouter 环境变量配置
├── clear-env.sh      # 清除 AgentRouter 环境变量配置
└── README.md         # 使用说明文档（本文件）
```

## 🎯 配置目的

这个独立的配置目录是为了：
- ✅ 避免与服务器上其他中转代理配置冲突
- ✅ 可以灵活切换不同的 API 配置
- ✅ 不影响全局环境变量
- ✅ 使用完毕后可以轻松清除配置

## 🚀 使用方法

### 方法一：临时启用 AgentRouter（推荐）

当您需要使用 AgentRouter 时，只需在终端中运行：

```bash
# 1. 加载 AgentRouter 配置
source /home/agentrouter-config/setup-env.sh

# 2. 进入您的项目目录
cd /path/to/your/project

# 3. 启动 Claude Code
claude
```

### 方法二：创建便捷命令别名

可以在您的 `~/.bashrc` 文件末尾添加以下别名（可选）：

```bash
# AgentRouter 快捷命令
alias agentrouter-on='source /home/agentrouter-config/setup-env.sh'
alias agentrouter-off='source /home/agentrouter-config/clear-env.sh'
```

添加后，重新加载配置：
```bash
source ~/.bashrc
```

然后就可以使用简短命令：
```bash
# 启用 AgentRouter
agentrouter-on

# 使用完毕后关闭
agentrouter-off
```

## 🔄 切换到其他中转代理

如果您需要使用其他中转代理，只需：

```bash
# 1. 清除 AgentRouter 配置
source /home/agentrouter-config/clear-env.sh

# 2. 加载其他中转代理的配置
source /path/to/other/proxy/setup.sh
```

## 📋 配置信息

当前配置的 AgentRouter 信息：

- **API 基础 URL**: `https://agentrouter.org/`
- **API Key**: `sk-ogYXyx9U4rE8ImCB3iWgQCq1bKyzvatLP1UKZJYjaPu68I9E`
- **文档地址**: https://docs.agentrouter.org/
- **控制台地址**: https://agentrouter.org/console/token

## ⚙️ 环境变量说明

此配置会设置以下环境变量：

| 环境变量 | 值 | 说明 |
|---------|-----|------|
| `ANTHROPIC_BASE_URL` | `https://agentrouter.org/` | AgentRouter API 基础 URL |
| `ANTHROPIC_AUTH_TOKEN` | `sk-ogYXyx9U...` | AgentRouter 认证 Token |
| `ANTHROPIC_API_KEY` | `sk-ogYXyx9U...` | AgentRouter API Key |

## 🔐 安全提示

- ⚠️ **请妥善保管您的 API Key**
- ⚠️ **不要将包含 API Key 的文件分享给他人**
- ⚠️ **建议定期更换 API Key**

## 🛠️ 常见问题

### Q: 为什么要使用 source 命令？
**A**: `source` 命令会在当前 shell 环境中执行脚本，使环境变量在当前终端会话中生效。如果直接运行脚本（如 `./setup-env.sh`），环境变量只会在子进程中生效，不会影响当前终端。

### Q: 如何验证配置是否生效？
**A**: 运行以下命令检查：
```bash
echo "ANTHROPIC_BASE_URL: $ANTHROPIC_BASE_URL"
echo "ANTHROPIC_API_KEY: $ANTHROPIC_API_KEY"
```

### Q: 配置在新终端中会失效吗？
**A**: 是的，这是设计如此。每个新终端都需要重新运行 `source` 命令加载配置，这样可以避免影响其他终端中的中转代理配置。

### Q: 如何更新 API Key？
**A**: 编辑 `/home/agentrouter-config/setup-env.sh` 文件，修改其中的 API Key 值即可。

## 📝 使用示例

### 示例 1：使用 AgentRouter 开发 Python 项目

```bash
# 1. 启用 AgentRouter
source /home/agentrouter-config/setup-env.sh

# 2. 进入项目目录
cd /home/my-python-project

# 3. 启动 Claude Code
claude

# 4. 在 Claude Code 中与 AI 对话开发项目
# "帮我创建一个 Flask Web 应用"

# 5. 开发完成后，退出 Claude Code (Ctrl+C 或输入 exit)

# 6. 如需切换到其他代理，清除配置
source /home/agentrouter-config/clear-env.sh
```

### 示例 2：使用别名快速切换

```bash
# 启用 AgentRouter
agentrouter-on

# 使用 Claude Code
cd /home/my-project && claude

# 使用完毕，关闭 AgentRouter
agentrouter-off

# 现在可以使用其他中转代理了
```

## 📞 技术支持

- **AgentRouter 官方文档**: https://docs.agentrouter.org/
- **AgentRouter Discord**: https://discord.gg/agentrouter
- **控制台管理**: https://agentrouter.org/console/token

## 🔄 更新日志

- **2025-11-05**: 初始版本创建
  - 创建独立配置目录
  - 添加环境变量加载和清除脚本
  - 创建详细使用说明文档

---

**注意**: 这个配置仅在当前终端会话中有效，不会影响服务器上的其他配置和进程。这是为了确保与其他中转代理的配置隔离，避免冲突。

