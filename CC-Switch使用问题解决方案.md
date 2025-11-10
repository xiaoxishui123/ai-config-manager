# CC-Switch 使用问题解决方案

## 📊 当前状态分析

### ✅ 正常运行的服务

1. **CC-Switch Web 界面** - 运行在 `http://8.148.70.18:7000/`
2. **Claude-code-router 服务** - 运行在 `http://127.0.0.1:3456`
3. **所有代理服务都在线**

### ❌ 问题症状

运行 `claude` 命令时出现错误：
```
401 {"error":{"code":400,"type":"authentication_error","message":"apikey格式错误
更多信息访问： https://www.88code.org "},"type":"error"}
```

### 🔍 问题根源

**CC-Switch 界面显示** `claude-code-router` 为"当前使用"  
**但实际 `claude` 命令** 使用的可能是其他配置（88code 或未配置）

**原因**：CC-Switch 的配置需要"应用"才能生效到系统环境变量中。

---

## 🎯 解决方案

### 方案一：通过 CC-Switch Web 界面切换（推荐）⭐

#### 步骤1：打开 CC-Switch 界面
```bash
# 浏览器访问
http://8.148.70.18:7000/
```

#### 步骤2：确保选择正确的配置
- 在 Web 界面中找到 `claude-code-router` 配置卡片
- **点击绿色的"启用"按钮**（或"使用中"按钮）

#### 步骤3：应用配置到系统
CC-Switch 应该会自动将配置应用到系统环境变量。如果没有，可能需要：

**方法A：使用 CC-Switch 提供的命令**
```bash
# 查看 CC-Switch 日志，找到配置应用命令
cat ~/.ai-configs/logs/*.log | grep -A 5 "apply\|enable\|activate"
```

**方法B：手动应用配置**
```bash
# 1. 导出 claude-code-router 配置到环境变量
export ANTHROPIC_BASE_URL="http://127.0.0.1:3456"
export ANTHROPIC_API_KEY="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"
export ANTHROPIC_MODEL="moonshotai/Kimi-K2-Instruct"
export ANTHROPIC_DEFAULT_MODEL="moonshotai/Kimi-K2-Instruct"

# 2. 测试
claude
```

#### 步骤4：验证配置
```bash
# 检查环境变量
echo "Base URL: $ANTHROPIC_BASE_URL"
echo "API Key: ${ANTHROPIC_API_KEY:0:25}..."
echo "Model: $ANTHROPIC_MODEL"

# 测试 claude 命令
claude --version
```

---

### 方案二：创建快速启动脚本

如果 CC-Switch 的配置切换不稳定，可以创建独立的启动脚本。

#### 创建启动脚本

```bash
cat > /home/ai-config-manager/启动claude-with-ccr.sh << 'EOF'
#!/bin/bash

# ========================================
# Claude Code with Claude-Code-Router
# ========================================

echo "🚀 正在启动 Claude Code (使用 claude-code-router)..."
echo ""

# 加载 claude-code-router 配置
export ANTHROPIC_BASE_URL="http://127.0.0.1:3456"
export ANTHROPIC_API_KEY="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"
export ANTHROPIC_MODEL="moonshotai/Kimi-K2-Instruct"
export ANTHROPIC_DEFAULT_MODEL="moonshotai/Kimi-K2-Instruct"
export ANTHROPIC_AUTH_TOKEN="$ANTHROPIC_API_KEY"

# 显示配置信息
echo "✅ 配置已加载"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🌐 Base URL: $ANTHROPIC_BASE_URL"
echo "🤖 Model: $ANTHROPIC_MODEL"
echo "🔑 API Key: ${ANTHROPIC_API_KEY:0:25}..."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# 启动 Claude Code
claude
EOF

chmod +x /home/ai-config-manager/启动claude-with-ccr.sh
```

#### 使用启动脚本

```bash
bash /home/ai-config-manager/启动claude-with-ccr.sh
```

---

### 方案三：修复88code配置（如果想用88code）

如果你想使用 88code 而不是 claude-code-router，需要修复 API Key。

#### 步骤1：检查88code配置
```bash
cat ~/.ai-configs/claude/88code.json | python3 -m json.tool
```

#### 步骤2：测试88code API Key
```bash
curl -s -X POST https://www.88code.org/api/v1/messages \
  -H "Content-Type: application/json" \
  -H "x-api-key: 88_9b2a42358f375f050f368cad147e8b3bda0cecbcdef12a9767c74f77558123e8" \
  -H "anthropic-version: 2023-06-01" \
  -d '{
    "model": "claude-sonnet-4-5-20250929",
    "messages": [{"role": "user", "content": "test"}],
    "max_tokens": 10
  }'
```

#### 步骤3：更新密钥（如果失效）
如果密钥失效，需要：
1. 访问 https://www.88code.org
2. 获取新的 API 密钥
3. 更新 `~/.ai-configs/claude/88code.json` 中的密钥

---

## 🔧 CC-Switch 配置管理说明

### 配置文件位置

所有代理配置存储在：
```
~/.ai-configs/claude/
├── 88code.json                    # 88code 中转服务
├── agentrouter-config.json        # AgentRouter
├── claude-code-router.json        # Claude Code Router ⭐
├── code-router-config.json        # Code Router
└── yunwu-ai.json                  # 云雾 AI
```

### 当前配置状态

| 配置名 | URL | 状态 | 速度 |
|--------|-----|------|------|
| claude-code-router | http://127.0.0.1:3456 | ✅ 在线 | 极快 ⚡⚡⚡ |
| 88code | https://www.88code.org/api | ✅ 在线 | 较快 ⚡ |
| agentrouter-config | https://agentrouter.org/ | ✅ 在线 | 很快 ⚡⚡ |
| code-router-config | https://api.codemirror.codes/ | ✅ 在线 | 中等 |
| yunwu-ai | https://yunwu.ai/v1 | ✅ 在线 | 中等 |

### Claude-Code-Router 配置详情

```json
{
  "env": {
    "ANTHROPIC_BASE_URL": "http://127.0.0.1:3456",
    "ANTHROPIC_API_KEY": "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",
    "ANTHROPIC_MODEL": "moonshotai/Kimi-K2-Instruct"
  }
}
```

**特点：**
- ✅ 使用本地 claude-code-router 服务
- ✅ 支持多模型路由（OpenRouter + SiliconFlow）
- ✅ 速度极快（本地服务）
- ✅ 已验证可正常工作

---

## 📝 快速命令参考

### 检查服务状态

```bash
# 检查 claude-code-router 服务
curl -s http://127.0.0.1:3456 | python3 -m json.tool

# 检查 CC-Switch 服务
curl -s http://8.148.70.18:7000/ | grep title

# 查看代理状态
cat ~/.ai-configs/proxy-status.json | python3 -m json.tool
```

### 检查环境变量

```bash
# 查看当前配置
env | grep -E "ANTHROPIC|CLAUDE"

# 应该看到：
# ANTHROPIC_BASE_URL=http://127.0.0.1:3456
# ANTHROPIC_API_KEY=sk-or-v1-...
# ANTHROPIC_MODEL=moonshotai/Kimi-K2-Instruct
```

### 测试 claude 命令

```bash
# 方法1：通过 echo 测试
echo "你好" | claude --print

# 方法2：通过交互测试
claude
> 你好
> exit
```

---

## ⚠️ 常见问题

### Q1：CC-Switch 显示"当前使用"但 claude 命令报错

**原因**：CC-Switch 的配置可能没有应用到当前终端会话。

**解决**：
1. 在 CC-Switch 界面重新点击"启用"
2. 或者使用启动脚本手动加载配置
3. 或者重新打开终端

### Q2：如何在不同配置之间切换？

**方法1：通过 CC-Switch Web 界面** ✅ 推荐
- 打开 http://8.148.70.18:7000/
- 选择想要的配置
- 点击"启用"按钮

**方法2：通过命令行**
```bash
# 切换到 claude-code-router
export ANTHROPIC_BASE_URL="http://127.0.0.1:3456"
export ANTHROPIC_API_KEY="sk-or-v1-..."

# 切换到 88code
export ANTHROPIC_BASE_URL="https://www.88code.org/api"
export ANTHROPIC_API_KEY="88_9b2a42358..."
```

### Q3：claude-code-router 服务没运行怎么办？

```bash
# 检查服务状态
bash /home/.claude-code-router/start-fixed.sh status

# 启动服务
bash /home/.claude-code-router/start-fixed.sh start

# 查看日志
tail -f /home/.claude-code-router/ccr.log
```

---

## 🎯 推荐使用方式

### 日常使用（推荐）

1. **使用 CC-Switch Web 界面管理配置**
   - 访问 http://8.148.70.18:7000/
   - 可视化选择和切换配置
   - 实时查看代理状态

2. **使用 claude-code-router 作为主配置**
   - 速度最快（本地服务）
   - 支持多模型
   - 已验证可用

### 快速切换方案

**创建别名（推荐）**

在 `~/.bashrc` 中添加：
```bash
# Claude Code 配置快速切换
alias claude-ccr='export ANTHROPIC_BASE_URL="http://127.0.0.1:3456" ANTHROPIC_API_KEY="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" && claude'
alias claude-88code='export ANTHROPIC_BASE_URL="https://www.88code.org/api" ANTHROPIC_API_KEY="88_9b2a42358f375f050f368cad147e8b3bda0cecbcdef12a9767c74f77558123e8" && claude'
```

使用：
```bash
# 使用 claude-code-router
claude-ccr

# 使用 88code
claude-88code
```

---

## 📞 技术支持

如果问题仍未解决，请提供以下信息：

1. **环境变量状态**
   ```bash
   env | grep -E "ANTHROPIC|CLAUDE"
   ```

2. **服务状态**
   ```bash
   curl -s http://127.0.0.1:3456 && echo "✅ claude-code-router 正常"
   ```

3. **CC-Switch 日志**
   ```bash
   cat ~/.ai-configs/logs/ccswitch.out | tail -50
   ```

4. **Claude 错误信息**
   - 完整的错误输出
   - 使用的命令

---

**最后更新**：2025-11-09 10:00  
**状态**：✅ 所有服务正常运行  
**问题**：配置未正确应用到 claude 命令

