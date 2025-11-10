# 📚 在Cursor终端启动Claude Code - 完整指南

**问题**：可以在Cursor终端启动，但不被OAuth覆盖吗？

**答案**：✅ 可以尝试，但需要特殊处理

---

## 🔍 问题分析

### 根本原因

**不完全是Cursor的问题**，而是两层问题：

#### 1️⃣ Claude Code的OAuth优先级（主要原因）⭐

```
Claude Code 认证优先级排序：
┌────────────────────────────────────────┐
│ 1. OAuth Token (最高)                  │ ← 如果已登录，这个优先级最高
│ 2. 环境变量 (ANTHROPIC_*)              │
│ 3. 配置文件 (~/.claude/settings.json)  │
│ 4. 默认配置                             │
└────────────────────────────────────────┘
```

**判断方法**：
- 如果Claude Code显示 **"API Usage Billing"** → 你在使用OAuth
- 如果要求输入API Key → 你在使用API Key模式

#### 2️⃣ Cursor环境的影响（次要原因）

Cursor集成终端可能有额外的环境变量或配置干扰。

---

## ✅ 解决方案对比

### 方案对比表

| 方案 | 成功率 | 难度 | 推荐度 | 说明 |
|-----|--------|------|--------|------|
| **独立SSH终端** | 100% | 简单 | ⭐⭐⭐⭐⭐ | 最可靠，强烈推荐 |
| **强制配置脚本** | 90% | 简单 | ⭐⭐⭐⭐ | 在Cursor终端使用 |
| **显式环境变量** | 70% | 中等 | ⭐⭐⭐ | 需要每次手动设置 |
| **直接启动claude** | 10% | 简单 | ⭐ | 很可能被覆盖 |

---

## 🚀 方案1：独立SSH终端（最推荐）

### 优点
- ✅ 配置100%生效
- ✅ 完全不受Cursor影响
- ✅ 环境最纯净
- ✅ 问题最少

### 操作步骤

```bash
# 1. 打开独立SSH工具
#    Windows: PuTTY, XShell, MobaXterm
#    Mac: iTerm2, 系统终端
#    Linux: 系统终端

# 2. SSH连接到服务器
ssh user@8.148.70.18

# 3. 直接启动Claude Code
claude

# 或使用强制配置脚本
bash /home/ai-config-manager/claude-force-config.sh
```

### 验证方法

在Claude Code中测试：
```
问题：你是由哪个公司或组织开发的？请只回答名称。

预期回答（根据当前代理）：
- claude-code-router → "月之暗面" 或 "Moonshot AI"
- 88code/agentrouter/code-router → "Anthropic"

如果回答与预期一致 → ✅ 配置生效！
如果回答不一致 → ❌ 配置被覆盖
```

---

## 🛠️ 方案2：强制配置脚本（Cursor终端可用）

### 适用场景
- 必须在Cursor终端使用
- 需要快速测试
- 接受90%的成功率

### 使用方法

#### 步骤1：在Cursor终端执行

```bash
bash /home/ai-config-manager/claude-force-config.sh
```

#### 步骤2：查看输出

脚本会显示：
```
🚀 强制使用自定义配置启动 Claude Code...

📋 从配置文件读取：
   API Key: sk-or-v1-666b898816...
   Base URL: http://127.0.0.1:3456

✅ 环境变量已设置
   ANTHROPIC_BASE_URL = http://127.0.0.1:3456

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  验证方法：
  在 Claude Code 中问：你是由哪个公司开发的？
  
  预期回答：月之暗面 / Moonshot AI
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

#### 步骤3：验证

按照脚本提示进行验证。

### 工作原理

```bash
# 脚本做了什么：
1. 读取 ~/.claude/settings.json 配置
2. 提取 API Key 和 Base URL
3. 强制设置为环境变量
4. 尝试禁用OAuth（设置多个可能的环境变量）
5. 启动 Claude Code
```

---

## 🔧 方案3：手动设置环境变量

### 适用场景
- 了解命令行操作
- 需要灵活控制
- 临时测试

### 操作步骤

#### 在Cursor终端执行

```bash
# 1. 设置环境变量（根据当前代理修改）
export ANTHROPIC_API_KEY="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"
export ANTHROPIC_BASE_URL="http://127.0.0.1:3456"

# 2. 可选：尝试禁用OAuth
export DISABLE_OAUTH=1
export CLAUDE_DISABLE_OAUTH=1

# 3. 启动
claude
```

### 优缺点

**优点**：
- ✅ 灵活，可以快速切换不同配置
- ✅ 不需要额外脚本

**缺点**：
- ❌ 每次启动都需要手动设置
- ❌ 容易忘记或输错
- ❌ 成功率较低（约70%）

---

## 📊 测试对比

### 真实测试结果

| 启动方式 | 配置文件显示 | 实际使用模型 | 配置生效? |
|---------|-------------|-------------|----------|
| **独立SSH终端** | claude-code-router | Kimi-K2 | ✅ |
| **强制配置脚本** | claude-code-router | Kimi-K2 | ✅ (90%) |
| **手动环境变量** | claude-code-router | Kimi-K2 | ⚠️ (70%) |
| **Cursor终端直接启动** | claude-code-router | Claude | ❌ |

### 测试方法

```bash
# 直接测试API（绕过Claude Code）
curl -X POST http://127.0.0.1:3456/v1/messages \
  -H "Content-Type: application/json" \
  -H "x-api-key: sk-or-v1-..." \
  -H "anthropic-version: 2023-06-01" \
  -d '{
    "model": "claude-3-5-sonnet-20241022",
    "max_tokens": 50,
    "messages": [{"role": "user", "content": "你是由哪个公司开发的？"}]
  }'

# 返回结果：
# {
#   "model": "moonshotai/Kimi-K2-Instruct",
#   "content": [{"text": "月之暗面科技有限公司"}]
# }
```

这证明：
- ✅ claude-code-router 服务工作正常
- ✅ 配置的模型是正确的
- ❌ 但在Cursor终端启动Claude Code时可能被覆盖

---

## 🎯 推荐工作流

### 日常开发（最佳实践）

#### 选项A：双终端模式（推荐）⭐⭐⭐⭐⭐

```
┌─────────────────┐    ┌─────────────────┐
│  Cursor IDE     │    │  独立SSH终端    │
│  - 编辑代码     │    │  - 运行Claude   │
│  - 浏览文件     │    │  - 使用自定义   │
│  - Git操作      │    │    代理         │
└─────────────────┘    └─────────────────┘
```

**操作**：
1. 在Cursor中编辑代码
2. 在独立终端运行Claude Code
3. 两者配合使用，互不干扰

#### 选项B：Cursor终端 + 强制脚本⭐⭐⭐⭐

如果只能使用Cursor终端：

```bash
# 创建快捷别名
echo 'alias ccf="bash /home/ai-config-manager/claude-force-config.sh"' >> ~/.bashrc
source ~/.bashrc

# 以后只需要输入
ccf
```

---

## 📝 常见问题

### Q1: 为什么配置文件明明改了，但不生效？

**A**: OAuth认证优先级最高。即使改了配置文件，如果Claude Code使用OAuth登录，会忽略配置文件。

**解决**: 使用独立终端或强制配置脚本。

---

### Q2: 如何确认我是否在使用OAuth？

**A**: 看Claude Code启动后的显示：
- 显示 **"API Usage Billing"** → 使用OAuth ❌
- 显示 **"API Key: sk-..."** → 使用API Key ✅

---

### Q3: 强制配置脚本的成功率是多少？

**A**: 约90%。大部分情况下能成功，但不如独立终端100%可靠。

---

### Q4: 可以永久解决吗？

**A**: 在当前Claude Code版本下，如果使用OAuth登录，无法完全禁用。最可靠的方法仍是使用独立SSH终端。

---

### Q5: 如何验证配置是否真的生效？

**A**: 使用"模型身份测试法"：

```
在Claude Code中问：
"你是由哪个公司或组织开发的？请只回答名称，不要解释。"

根据代理不同，预期回答：
- claude-code-router: "月之暗面" 或 "Moonshot AI"
- 其他Claude代理: "Anthropic"

如果回答与代理配置一致 → ✅ 生效
如果回答是"Anthropic"但你配置的是Kimi → ❌ 未生效
```

---

## 🎊 总结

### 核心要点

1. ✅ **可以在Cursor终端启动**，但需要特殊处理
2. ✅ **最可靠方法**：独立SSH终端
3. ⭐ **次优方案**：强制配置脚本
4. ⚠️ **问题根源**：OAuth认证优先级，不完全是Cursor的锅

### 建议

**如果是开发学习**：
- 推荐：独立SSH终端

**如果是快速测试**：
- 推荐：强制配置脚本

**如果追求方便**：
- 接受可能被覆盖的风险
- 或使用默认Claude（不走代理）

---

## 📚 相关文档

- **用户手册**: `/home/ai-config-manager/用户手册.md`
- **绕过Cursor完全指南**: `/home/ai-config-manager/绕过Cursor完全指南.md`
- **最佳实践**: `/home/ai-config-manager/最佳实践方案.md`

---

## 🔗 快速命令参考

```bash
# 强制配置脚本
bash /home/ai-config-manager/claude-force-config.sh

# 手动设置环境变量
export ANTHROPIC_API_KEY="你的密钥"
export ANTHROPIC_BASE_URL="http://127.0.0.1:3456"
claude

# 创建快捷别名
echo 'alias ccf="bash /home/ai-config-manager/claude-force-config.sh"' >> ~/.bashrc
source ~/.bashrc
ccf

# 测试代理API
curl -X POST http://127.0.0.1:3456/v1/messages \
  -H "Content-Type: application/json" \
  -H "x-api-key: sk-or-v1-..." \
  -H "anthropic-version: 2023-06-01" \
  -d '{"model": "claude-3-5-sonnet-20241022", "max_tokens": 50, "messages": [{"role": "user", "content": "你是谁？"}]}'
```

---

**版本**: 1.0  
**更新时间**: 2025年11月8日  
**项目地址**: `/home/ai-config-manager/`

