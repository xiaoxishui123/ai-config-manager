# 使用 Claude Code Router 启动 Claude Code

## 🚀 快速启动

### 方式一：使用启动脚本（推荐）

```bash
bash /home/ai-config-manager/start-claude.sh
```

**优点**：
- ✅ 自动清除环境变量冲突
- ✅ 自动加载正确的配置
- ✅ 自动切换到工作目录
- ✅ 适合日常使用

---

### 方式二：手动加载环境变量

如果你想在当前 shell 中设置环境变量而不启动新的 claude 会话：

```bash
# 清除冲突的环境变量
unset ANTHROPIC_BASE_URL ANTHROPIC_API_KEY ANTHROPIC_AUTH_TOKEN

# 加载 claude-code-router 配置
export ANTHROPIC_AUTH_TOKEN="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"
export ANTHROPIC_API_KEY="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"
export ANTHROPIC_BASE_URL="http://127.0.0.1:3456"
export ANTHROPIC_DEFAULT_MODEL="google/gemini-2.5-pro"
export ANTHROPIC_MODEL="google/gemini-2.5-pro"

# 切换到工作目录
cd /home/ai-config-manager

# 启动 Claude Code
claude
```

---

### 方式三：临时使用（单次命令）

```bash
cd /home/ai-config-manager && \
ANTHROPIC_BASE_URL="http://127.0.0.1:3456" \
ANTHROPIC_API_KEY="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" \
ANTHROPIC_MODEL="google/gemini-2.5-pro" \
claude
```

---

## 📋 配置说明

### 当前配置

- **API 端点**: `http://127.0.0.1:3456` (claude-code-router)
- **默认模型**: `google/gemini-2.5-pro` (通过 OpenRouter)
- **备用模型**:
  - `anthropic/claude-sonnet-4`
  - `anthropic/claude-opus-4.1`
- **API 密钥**: `sk-or-v1-ca103...a5e5`

### 可用模型

在 Claude Code 中，你可以使用 `/model` 命令切换模型：

```
/model google/gemini-2.5-pro     # 默认，速度快，成本低
/model anthropic/claude-sonnet-4  # 平衡，性能优秀
/model anthropic/claude-opus-4.1  # 最强，成本高
```

---

## 🔧 故障排除

### 问题1: 仍然报错 "apikey格式错误 更多信息访问：https://www.88code.org"

**原因**: 环境变量没有正确加载，Claude Code 仍在使用 88code 的配置

**解决方案**:
```bash
# 方案A: 使用启动脚本（推荐）
bash /home/ai-config-manager/start-claude.sh

# 方案B: 在新终端中启动
# 1. 打开新的终端窗口
# 2. 运行启动脚本
bash /home/ai-config-manager/start-claude.sh
```

---

### 问题2: 提示 "Insufficient credits" (余额不足)

**原因**: OpenRouter 账户余额不足

**解决方案**:
1. 访问 OpenRouter 充值页面：https://openrouter.ai/settings/credits
2. 充值后即可使用

---

### 问题3: claude-code-router 服务未运行

**检查服务状态**:
```bash
cd /home/ai-config-manager/claude-code-router
bash start.sh status
```

**启动服务**:
```bash
cd /home/ai-config-manager/claude-code-router
bash start.sh start
```

**查看服务日志**:
```bash
cd /home/ai-config-manager/claude-code-router
bash start.sh logs
```

---

## 🎯 最佳实践

### 为不同项目创建别名

在 `~/.bashrc` 中添加：

```bash
# 88code Claude
alias claude-88code='cd /home/88code-claude && bash clean-start.sh'

# Claude Code Router
alias claude-ccr='bash /home/ai-config-manager/start-claude.sh'

# AI Config Manager 项目
alias ai-config='cd /home/ai-config-manager && bash start-claude.sh'
```

然后运行 `source ~/.bashrc` 重新加载配置。

之后你可以直接使用：
```bash
claude-88code   # 使用 88code 服务
claude-ccr      # 使用 claude-code-router
ai-config       # 在 ai-config-manager 项目中使用
```

---

## 📞 需要帮助？

### 检查配置

```bash
# 查看当前环境变量
env | grep -i anthropic

# 查看 claude-code-router 配置
cat /home/ai-config-manager/claude-code-router/config.json

# 查看全局 Claude 配置
cat ~/.claude/settings.json
```

### 验证连接

```bash
# 测试 claude-code-router API
curl -X POST http://127.0.0.1:3456/v1/messages \
  -H "Content-Type: application/json" \
  -H "x-api-key: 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" \
  -H "anthropic-version: 2023-06-01" \
  -d '{
    "model": "google/gemini-2.5-pro",
    "max_tokens": 50,
    "messages": [{"role": "user", "content": "hello"}]
  }'
```

---

**版本**: 1.0
**最后更新**: 2025-11-10
**维护者**: AI 配置管理团队
