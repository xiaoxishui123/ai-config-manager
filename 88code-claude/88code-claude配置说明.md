# 88Code Claude Code 与 Claude Code Router 配置说明

## 🎯 核心区别

您目前有两个完全不同的 Claude Code 系统：

| 项目 | 命令 | 配置位置 | API 服务 | 用途 |
|------|------|----------|----------|------|
| **Claude Code Router** | `ccr code` | `/home/.claude-code-router/` | OpenRouter (openrouter.ai) | 多模型路由服务 |
| **88Code Claude Code** | `claude` | 环境变量 (~/.bashrc) | 88code.org 中转服务 | Anthropic 官方模型中转 |

**两者可以并存，互不冲突！**

---

## ✅ 配置方案对比

### 方案一：Claude Code Router（已配置）

**特点：**
- ✅ 多模型支持（Claude、Gemini、Kimi 等）
- ✅ 灵活的路由规则
- ✅ 已经配置完成

**启动方式：**
```bash
cd /home/.claude-code-router
source env.sh
ccr code
```

**配置文件：**
- 配置文件：`/home/.claude-code-router/config.json`
- 环境变量：`/home/.claude-code-router/env.sh`
- API密钥：存储在 config.json 中

### 方案二：88Code Claude Code（待配置）

**特点：**
- ✅ 使用 88code.org 中转服务
- ✅ 官方 Claude Code 体验
- ✅ 适合国内用户

**启动方式：**
```bash
# 方式1：使用 88code 专用启动脚本（推荐）
bash /home/88code-start.sh

# 方式2：手动启动
source /home/.bashrc
claude
```

**配置位置：**
- 配置文件：`~/.bashrc` (环境变量)
- API密钥：存储在环境变量中

---

## 🔧 分别配置方案

### 步骤一：为 88Code 创建独立配置文件

创建 `/home/88code-env.sh`：
```bash
#!/bin/bash
# 88Code Claude Code 专用环境变量
export ANTHROPIC_BASE_URL="https://www.88code.org/api"
export ANTHROPIC_AUTH_TOKEN="您的88code_API密钥"

echo "✅ 88Code Claude Code 环境已加载"
echo "🔑 Base URL: $ANTHROPIC_BASE_URL"
echo "🔑 Token: ${ANTHROPIC_AUTH_TOKEN:0:20}..."
```

### 步骤二：创建 88Code 专用启动脚本

创建 `/home/88code-start.sh`：
```bash
#!/bin/bash
# 88Code Claude Code 启动脚本

echo "🚀 正在启动 88Code Claude Code..."

# 加载 88Code 环境变量
source /home/88code-env.sh

# 启动 Claude Code
claude
```

### 步骤三：修改 ~/.bashrc（可选，用于永久配置）

如果想让 88Code 配置永久生效，在 `~/.bashrc` 末尾添加：
```bash
# ========================================
# 88Code Claude Code 配置
# ========================================
export ANTHROPIC_BASE_URL="https://www.88code.org/api"
export ANTHROPIC_AUTH_TOKEN="您的88code_API密钥"
```

**注意：** 这会让 `claude` 命令默认使用 88Code 服务。

---

## 🚀 使用方式对比

### 使用 Claude Code Router (OpenRouter)
```bash
# 进入目录
cd /home/.claude-code-router

# 加载配置
source env.sh

# 启动（多模型路由）
ccr code
```

**优势：**
- 可以使用多个模型（Claude、Gemini、Kimi）
- 灵活的路由规则
- 更多自定义选项

### 使用 88Code Claude Code
```bash
# 方式1：使用启动脚本（推荐）
bash /home/88code-start.sh

# 方式2：手动启动
source /home/88code-env.sh
claude

# 方式3：如果已配置到 ~/.bashrc
claude  # 直接使用
```

**优势：**
- 官方 Claude Code 体验
- 88code.org 专门优化的中转服务
- 更稳定的国内访问

---

## 🎯 推荐使用策略

### 场景一：需要使用多个 AI 模型
**推荐：** 使用 Claude Code Router
```bash
cd /home/.claude-code-router && source env.sh && ccr code
```

### 场景二：只使用 Claude 模型
**推荐：** 使用 88Code Claude Code
```bash
bash /home/88code-start.sh
```

### 场景三：两者都想随时切换
**方案：** 创建别名命令

在 `~/.bashrc` 中添加：
```bash
# 快速启动别名
alias ccr-start='cd /home/.claude-code-router && source env.sh && ccr code'
alias 88code-start='bash /home/88code-start.sh'
```

使用时：
```bash
# 启动 Claude Code Router
ccr-start

# 启动 88Code Claude Code
88code-start
```

---

## ⚠️ 环境变量冲突说明

### 潜在冲突点
两个系统都使用 `ANTHROPIC_API_KEY` 环境变量，但：
- Claude Code Router：通过 `env.sh` 临时设置（仅在 ccr code 会话中生效）
- 88Code：通过 `~/.bashrc` 永久设置（影响所有新终端）

### 避免冲突的方法

**方法一：使用独立启动脚本（推荐）**
- Claude Code Router：`source /home/.claude-code-router/env.sh && ccr code`
- 88Code：`source /home/88code-env.sh && claude`

**优点：** 配置隔离，互不影响

**方法二：不在 ~/.bashrc 中配置 88Code**
- 仅通过 `88code-start.sh` 启动
- 每次使用时手动加载环境变量

**优点：** 完全隔离，灵活控制

**方法三：在 ~/.bashrc 中智能判断**
```bash
# 根据当前目录自动切换配置
if [[ "$PWD" == "/home/.claude-code-router"* ]]; then
    # 在 claude-code-router 目录中，不设置 88code 环境变量
    :
else
    # 其他目录，设置 88code 环境变量
    export ANTHROPIC_BASE_URL="https://www.88code.org/api"
    export ANTHROPIC_AUTH_TOKEN="您的88code_API密钥"
fi
```

---

## 📋 配置检查清单

### Claude Code Router 配置检查
- [ ] 目录存在：`/home/.claude-code-router/`
- [ ] 配置文件：`config.json` 包含 OpenRouter 配置
- [ ] 环境脚本：`env.sh` 可执行
- [ ] 启动命令：`ccr code` 可用

### 88Code Claude Code 配置检查
- [ ] Claude Code 已安装：`claude --version` 有输出
- [ ] 创建环境脚本：`/home/88code-env.sh`
- [ ] 创建启动脚本：`/home/88code-start.sh`
- [ ] 获取 API 密钥：从 https://www.88code.org 获取

---

## 🎉 下一步操作

### 完成 88Code 配置

1. **获取 API 密钥**
   - 访问：https://www.88code.org
   - 创建 API 密钥

2. **告诉我密钥，我会帮您完成配置**
   - 自动创建 `/home/88code-env.sh`
   - 自动创建 `/home/88code-start.sh`
   - 设置正确的权限
   - 测试配置是否成功

3. **开始使用**
   ```bash
   # 启动 88Code Claude Code
   bash /home/88code-start.sh
   ```

---

## 💡 总结

**两个系统的关系：**
- 🔵 **Claude Code Router** = 多模型路由平台（OpenRouter）
- 🟢 **88Code Claude Code** = Anthropic Claude 专用中转服务

**配置策略：**
- ✅ **可以并存** - 使用不同的启动命令
- ✅ **配置隔离** - 使用独立的配置文件
- ✅ **按需选择** - 根据需求选择合适的工具

**推荐方案：**
- 日常使用 Claude Code Router（多模型支持）
- 需要官方体验时使用 88Code Claude Code
- 通过启动脚本快速切换


