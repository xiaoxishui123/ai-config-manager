# 🎯 绕过Cursor完全指南

> **重要发现**: 不是Cursor在"拦截",而是**两个层面的问题**

---

## 📋 问题分析

### 问题层面1: OAuth认证优先级 (核心原因)

**发现**: 当Claude Code使用OAuth登录时,会忽略所有自定义配置

```
Claude Code 认证优先级:
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
优先级1: OAuth Token (订阅登录) ← 你当前的状态
  ├─ 直连 Anthropic 官方 API
  ├─ 忽略 settings.json 的 apiBaseUrl
  └─ 忽略环境变量配置

优先级2: API Key Helper (自定义脚本)
优先级3: API Key (环境变量)  
优先级4: API Key (settings.json)
优先级5: 默认配置
```

**判断方法**: 
- 如果Claude Code显示 "**API Usage Billing**" → 你正在使用OAuth
- 如果要求输入API Key → 你在使用API Key模式

---

### 问题层面2: Cursor IDE环境拦截

**发现**: 在Cursor集成终端运行时,Cursor接管了Claude Code的通信

```
┌─────────────────┐
│  Cursor IDE     │
│  集成终端       │
└────────┬────────┘
         ↓
    (端口 26177)
         ↓
┌─────────────────┐
│  Claude Code    │ ← settings.json 被Cursor接管
└────────┬────────┘
         ↓
┌─────────────────┐
│ Anthropic API   │
└─────────────────┘
```

---

## ✅ 绕过Cursor的7大方案

### 方案1: 在独立终端运行 ⭐⭐⭐⭐⭐

**推荐度**: 最高 | **难度**: 最简单 | **效果**: 最直接

#### 原理
完全绕开Cursor环境,在独立的SSH终端中运行Claude Code

#### 操作步骤

```bash
# 1. 使用独立SSH工具连接服务器
#    推荐工具: PuTTY / XShell / iTerm2 / 系统终端
#    ❌ 不要使用Cursor的集成终端!

# 2. 设置环境变量
export ANTHROPIC_API_KEY="你的API密钥"
export ANTHROPIC_BASE_URL="http://127.0.0.1:3456"

# 3. 启动Claude Code
claude

# 4. (可选) 在另一个终端监控日志验证
tail -f /home/ai-config-manager/claude-code-router/ccr.log
```

#### 验证方法
```bash
# 在Claude Code中发送消息后,检查日志
# 如果日志有活动 → 成功绕过!
# 如果日志无活动 → 检查其他配置
```

---

### 方案2: 使用88code-claude配置 ⭐⭐⭐⭐

**推荐度**: 新手推荐 | **难度**: 非常简单 | **效果**: 稳定可靠

#### 特点
- ✅ 一键启动,最简单
- ✅ 使用88code.org官方代理
- ✅ 支持Claude全系列模型
- ✅ 配置独立,不影响Cursor

#### 快速使用

```bash
# 方式A: 使用快捷命令(推荐)
bash /home/ai-config-manager/更新别名.sh
source ~/.bashrc
88code

# 方式B: 手动启动
cd /home/ai-config-manager/88code-claude
bash start.sh
```

---

### 方案3: 使用agentrouter-config ⭐⭐⭐⭐

**推荐度**: 高 | **难度**: 简单 | **效果**: 最灵活

#### 特点
- ✅ 使用环境变量,完全独立
- ✅ 支持快速启用/禁用
- ✅ 不影响任何其他配置
- ✅ 适合频繁切换使用

#### 快速使用

```bash
# 方式A: 使用快捷命令
bash /home/ai-config-manager/更新别名.sh
source ~/.bashrc
agentrouter-on  # 启用
claude
agentrouter-off # 用完后禁用

# 方式B: 手动启动
source /home/ai-config-manager/agentrouter-config/setup-env.sh
claude
```

---

### 方案4: 使用code-router-config ⭐⭐⭐⭐⭐

**推荐度**: 最高 | **难度**: 非常简单 | **效果**: 稳定可靠

#### 特点
- ✅ 已预配置API密钥,开箱即用
- ✅ 无限额度,永不过期
- ✅ Code Router (codemirror.codes) 官方平台
- ✅ 与88code、AgentRouter同样简单
- ✅ 环境变量方式,不影响配置文件

#### 快速使用

```bash
# 方式A: 使用快捷命令(推荐)
bash /home/ai-config-manager/更新别名.sh
source ~/.bashrc
code-router-on  # 启用
claude          # 使用
code-router-off # 用完禁用

# 方式B: 手动设置
source /home/ai-config-manager/code-router-config/setup-env.sh
claude

# 查看环境变量
env | grep ANTHROPIC
```

#### 适用场景
- ✅ 日常开发使用
- ✅ 需要稳定的Claude服务
- ✅ 需要无限额度
- ✅ 不想频繁切换配置

#### 注意事项
- 💡 使用环境变量,不修改配置文件
- 💡 可以随时启用/禁用
- 💡 与其他代理灵活切换

---

### 方案5: 使用claude-code-router ⭐⭐⭐⭐⭐

**推荐度**: 最高(高级用户) | **难度**: 中等 | **效果**: 最强大

#### 特点
- ✅ 智能路由,支持多模型(Claude + Gemini + Kimi)
- ✅ 自动选择最佳模型
- ✅ 提供Web界面管理
- ✅ 日志完整,便于调试
- ✅ 适合复杂任务和实验

#### 快速使用

```bash
# 方式A: 使用快捷命令
bash /home/ai-config-manager/更新别名.sh
source ~/.bashrc
ccr-start   # 启动服务
ccr-status  # 查看状态
ccr-stop    # 停止服务

# 方式B: 手动启动
cd /home/ai-config-manager/claude-code-router
./start.sh start

# 然后在独立终端设置环境变量并运行claude
export ANTHROPIC_API_KEY="你的密钥"
export ANTHROPIC_BASE_URL="http://127.0.0.1:3456"
claude
```

---

### 方案6: 创建Shell别名 ⭐⭐⭐⭐

**推荐度**: 日常使用推荐 | **难度**: 简单 | **效果**: 最方便

#### 特点
- ✅ 一个命令快速切换
- ✅ 可以保留多种配置
- ✅ 适合不同使用场景
- ✅ 不影响任何现有配置

#### 配置方法

```bash
# 自动配置(推荐)
bash /home/ai-config-manager/更新别名.sh
source ~/.bashrc

# 或手动添加到 ~/.bashrc
cat >> ~/.bashrc << 'ALIASES'

# Claude Code - Cursor内使用(OAuth,真Claude)
alias claude-cursor='claude'

# Claude Code - 88code代理
alias claude-88code='cd /home/ai-config-manager/88code-claude && bash start.sh'

# Claude Code - AgentRouter
alias claude-agent='source /home/ai-config-manager/agentrouter-config/setup-env.sh && claude'

# Claude Code - Code Router
alias claude-coderouter='source /home/ai-config-manager/code-router-config/setup-env.sh && claude'

# Claude Code - 智能路由
alias claude-router='export ANTHROPIC_API_KEY="你的密钥" && export ANTHROPIC_BASE_URL="http://127.0.0.1:3456" && claude'

# 快捷命令
alias 88code='cd /home/ai-config-manager/88code-claude && bash start.sh'
alias code-router-on='source /home/ai-config-manager/code-router-config/setup-env.sh'
alias code-router-off='source /home/ai-config-manager/code-router-config/clear-env.sh'
alias ccr-start='cd /home/ai-config-manager/claude-code-router && ./start.sh start'
alias ccr-stop='cd /home/ai-config-manager/claude-code-router && ./start.sh stop'

ALIASES

source ~/.bashrc
```

#### 使用示例

```bash
# 场景1: 在Cursor内使用(OAuth模式)
claude-cursor

# 场景2: 使用88code代理
claude-88code

# 场景3: 使用AgentRouter
claude-agent

# 场景4: 使用Code Router(预配置密钥)
code-router-on
claude

# 场景5: 使用智能路由
ccr-start         # 先启动服务
claude-router     # 在独立终端运行
```

---

### 方案7: 退出OAuth登录 ⭐⭐⭐

**推荐度**: 彻底解决 | **难度**: 较高 | **效果**: 永久生效

#### ⚠️ 警告
- ❌ 会失去Claude订阅账户便利性
- ❌ 需要手动管理API Key
- ❌ 影响当前所有OAuth功能

#### 适用情况
- 你完全不需要使用Claude官方账户
- 你有自己的API Key或代理
- 你想彻底使用自定义代理

#### 操作步骤

```bash
# 1. 备份当前配置(重要!)
cp -r /root/.claude /root/.claude-backup-$(date +%Y%m%d-%H%M%S)

# 2. 清除OAuth数据
rm -rf /root/.claude/session-env/*
rm -rf /root/.claude/history.jsonl

# 3. 编辑配置文件,移除OAuth相关字段
vim /root/.claude.json
# 删除这些字段:
#   - customApiKeyResponses
#   - 其他OAuth相关配置

# 4. 确保settings.json正确
cat > /root/.claude/settings.json << 'JSON'
{
  "$schema": "https://json.schemastore.org/claude-code-settings.json",
  "apiBaseUrl": "http://127.0.0.1:3456",
  "env": {
    "ANTHROPIC_API_KEY": "你的API密钥",
    "ANTHROPIC_BASE_URL": "http://127.0.0.1:3456"
  }
}
JSON

# 5. 重启Claude Code
claude
# 会提示登录,选择"API Key"方式而不是OAuth
```

---

## 🎯 方案选择指南

| 你的需求 | 推荐方案 | 原因 |
|---------|---------|------|
| 刚开始使用,想要最简单 | 方案2 (88code) | 一键启动,稳定可靠 |
| 需要频繁切换配置 | 方案3 (agentrouter) | 环境变量独立,随时切换 |
| 需要无限额度 | 方案4 (code-router) | 无限额度,永不过期 |
| 想要最强大的功能 | 方案5 (claude-code-router) | 多模型智能路由 |
| 日常使用,需要方便 | 方案6 (Shell别名) | 一个命令搞定所有场景 |
| 临时测试,不想改配置 | 方案1 (独立终端) | 最简单直接 |
| 彻底不用Cursor | 方案7 (退出OAuth) | 永久生效 |

---

## 📊 方案对比表

| 方案 | 推荐度 | 难度 | 是否影响Cursor | 是否需要重启 | 灵活性 | 特色 |
|-----|-------|------|--------------|------------|--------|------|
| 独立终端运行 | ⭐⭐⭐⭐⭐ | 最简单 | ❌ 否 | ❌ 否 | ⭐⭐⭐⭐ | 最直接 |
| 88code-claude | ⭐⭐⭐⭐⭐ | 非常简单 | ❌ 否 | ❌ 否 | ⭐⭐⭐ | 最稳定 |
| agentrouter-config | ⭐⭐⭐⭐ | 简单 | ❌ 否 | ❌ 否 | ⭐⭐⭐⭐⭐ | 最灵活 |
| code-router-config | ⭐⭐⭐⭐⭐ | 非常简单 | ❌ 否 | ❌ 否 | ⭐⭐⭐⭐⭐ | 无限额度 |
| claude-code-router | ⭐⭐⭐⭐⭐ | 中等 | ❌ 否 | ✅ 是 | ⭐⭐⭐⭐⭐ | 多模型 |
| Shell别名 | ⭐⭐⭐⭐ | 简单 | ❌ 否 | ❌ 否 | ⭐⭐⭐⭐⭐ | 最方便 |
| 退出OAuth | ⭐⭐⭐ | 较高 | ✅ 是 | ✅ 是 | ⭐⭐⭐⭐⭐ | 永久生效 |

---

## 🚀 快速开始(推荐流程)

### 步骤1: 更新快捷命令

```bash
cd /home/ai-config-manager
bash 更新别名.sh
source ~/.bashrc
```

### 步骤2: 测试一个方案

```bash
# 推荐新手: 88code(最简单)
88code

# 或: 启动Web控制台(可视化管理)
ai-web
```

### 步骤3: 验证是否生效

```bash
# 在另一个终端监控日志
tail -f /home/ai-config-manager/*/ccr.log

# 在Claude Code中发送消息
# 如果日志有活动 → 成功!
```

---

## 🔧 问题排查

### 问题1: 修改配置后不生效

**可能原因**: 
- 在Cursor集成终端运行 → 换用独立SSH终端
- OAuth登录优先级太高 → 使用环境变量或退出OAuth
- 环境变量未生效 → 确认已export且在同一终端会话

**解决方法**:
```bash
# 1. 检查当前环境
env | grep ANTHROPIC

# 2. 确保在独立终端
# 不要使用Cursor的集成终端!

# 3. 使用环境变量强制配置
export ANTHROPIC_API_KEY="你的密钥"
export ANTHROPIC_BASE_URL="http://127.0.0.1:3456"
claude
```

---

### 问题2: 如何确认是否在使用自定义代理?

**检查方法**:

```bash
# 方法1: 监控代理日志
tail -f /home/ai-config-manager/claude-code-router/ccr.log
# 发送消息后查看日志,有活动=正在使用代理

# 方法2: 询问模型身份
# 在Claude Code中问: "你是由哪个公司开发的?"
# 如果回答"月之暗面"等 → 使用了Kimi等替代模型
# 如果回答"Anthropic" → 使用的是真Claude

# 方法3: 检查启动信息
# 查看Claude Code启动时显示的信息
# "API Usage Billing" → OAuth模式(无法用自定义代理)
# 其他 → 可能可以使用自定义代理
```

---

### 问题3: 多个方案可以同时使用吗?

**回答**: 可以,但不建议同时启用

**最佳实践**:
```bash
# 场景1: Cursor内开发(使用OAuth,真Claude)
# 直接在Cursor内使用,不做任何配置

# 场景2: 独立终端测试(使用代理)
# 打开独立SSH终端
88code          # 或其他代理方案

# 场景3: 灵活切换
agentrouter-on  # 临时启用代理
claude
agentrouter-off # 用完禁用
```

---

## 📚 相关文档

- **项目主文档**: `/home/ai-config-manager/README.md`
- **88code使用指南**: `/home/ai-config-manager/88code-claude/README.md`
- **AgentRouter指南**: `/home/ai-config-manager/agentrouter-config/README.md`
- **Code Router指南**: `/home/ai-config-manager/code-router-config/Code-Router快速开始.md`
- **Claude Code Router**: `/home/ai-config-manager/claude-code-router/部署文档.md`
- **交互式配置工具**: `bash /home/ai-config-manager/绕过Cursor配置指南.sh`

---

## 💡 核心结论

### ✅ 可以完全绕过Cursor

**关键点**:
1. **使用独立终端** - 不使用Cursor的集成终端
2. **使用环境变量** - 强制指定API配置
3. **使用独立配置** - 四大代理系统都是独立的
4. **退出OAuth登录** - 彻底解决优先级问题

### ❌ 不需要修改Cursor

**理由**:
- Cursor本身没有拦截API请求
- 只是OAuth优先级和运行环境的问题
- 使用独立终端就能完全绕过

### 🎯 最佳实践

**推荐配置**:
```bash
# 1. 更新别名(一次性)
bash /home/ai-config-manager/更新别名.sh
source ~/.bashrc

# 2. Cursor内正常使用(OAuth模式)
# 无需任何配置,享受真Claude

# 3. 需要使用代理时,打开独立终端
88code              # 最简单
# 或
claude-agent        # 最灵活
# 或
ccr-start && claude-router  # 最强大
```

---

## 🎊 总结

1. **问题本质**:
   - 不是Cursor的问题
   - 是OAuth优先级 + 运行环境的问题

2. **解决核心**:
   - 使用独立终端
   - 使用环境变量
   - 使用独立配置系统

3. **最佳方案**:
   - 日常: Cursor内使用OAuth(真Claude)
   - 测试: 独立终端使用代理(88code等)
   - 灵活: 使用Shell别名快速切换

4. **立即行动**:
   ```bash
   bash /home/ai-config-manager/绕过Cursor配置指南.sh
   ```

---

**祝你使用愉快! 🚀**

