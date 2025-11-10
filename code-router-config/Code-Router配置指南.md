# Code Router 平台 Claude Code 配置指南

## 📋 配置概述

本指南帮助你将Claude Code配置为使用Code Router平台（https://api.codemirror.codes）作为API提供商。

## ✅ 环境检查结果

- ✓ Node.js: v20.19.4
- ✓ npm: 10.8.2
- ✓ Claude Code: v2.0.27 已安装

## 🔑 配置步骤

### 步骤1: 获取API密钥

1. 访问 Code Router 平台：https://api.codemirror.codes
2. 登录你的账户
3. 进入"API设置"或"密钥管理"页面
4. 复制你的API密钥（格式类似：`sk-xxx...`）

⚠️ **重要提示**：API密钥是访问服务的凭证，请妥善保管，不要分享给他人。

### 步骤2: 配置环境变量

根据Code Router平台要求，需要配置以下环境变量：

#### 方式一：自动配置（推荐，需要网络）

```bash
# 替换"你的API_KEY"为实际的API密钥
curl -fsSL https://gist.github.com/Coder-Router/47f76fbed734d485b0ab6defd66e5317/raw | bash -s -- "你的API_KEY"
```

#### 方式二：手动编辑配置文件（更稳定）

1. 打开或创建配置文件：

```bash
mkdir -p ~/.claude
nano ~/.claude/settings.json
```

2. 添加以下配置内容（**替换"你的API_KEY"为实际密钥**）：

```json
{
  "env": {
    "ANTHROPIC_BASE_URL": "https://api.codemirror.codes/",
    "ANTHROPIC_AUTH_TOKEN": "你的API_KEY"
  }
}
```

3. 保存文件：
   - 按 `Ctrl + O` 保存
   - 按 `Enter` 确认
   - 按 `Ctrl + X` 退出

### 步骤3: 验证安装结果

重启终端后，运行以下命令验证：

```bash
claude -v
```

**预期输出**：
```
claude-code@2.0.27
```

如果看到版本号，说明Claude Code已成功安装配置。

### 步骤4: 测试Claude Code

现在可以在任意项目中使用`claude`命令：

```bash
# 启动交互式会话
claude

# 或者直接提问
claude "请帮我分析这段代码"
```

## 📝 配置文件示例

### 完整的 ~/.claude/settings.json 示例

```json
{
  "env": {
    "ANTHROPIC_BASE_URL": "https://api.codemirror.codes/",
    "ANTHROPIC_AUTH_TOKEN": "sk-your-actual-api-key-here"
  }
}
```

💡 **提示**: 配置模板文件位于 `/home/code-router-config/settings.json.template`

### 权限配置（可选）

如果需要额外的权限配置，可以在同一文件中添加：

```json
{
  "env": {
    "ANTHROPIC_BASE_URL": "https://api.codemirror.codes/",
    "ANTHROPIC_AUTH_TOKEN": "你的API_KEY"
  },
  "permissions": {
    "allow": [
      "Bash(*)",
      "Read(**)",
      "Write(**)"
    ],
    "deny": [],
    "ask": []
  }
}
```

## 🚀 快速开始使用

### 基础命令

```bash
# 启动交互式会话
claude

# 显示帮助
claude --help

# 显示版本
claude -v

# 继续上次对话
claude --continue
```

### 在项目中使用

```bash
# 进入你的项目目录
cd /home/your-project

# 启动Claude Code
claude

# 在交互界面中：
> 请帮我分析这个项目的结构
> /file main.py  # 加载文件
> 请优化这段代码
```

### 常用交互命令

| 命令 | 说明 |
|------|------|
| `/help` | 显示帮助信息 |
| `/status` | 显示当前状态 |
| `/file <filename>` | 加载文件进行分析 |
| `/clear` | 清除对话历史 |
| `/model` | 选择AI模型 |
| `/config` | 查看配置 |
| `/exit` | 退出 |

## 🔧 故障排除

### 问题1: API密钥错误

**错误信息**：`Invalid API key` 或 `401 Unauthorized`

**解决方案**：
1. 检查 `~/.claude/settings.json` 中的API密钥是否正确
2. 确认在Code Router平台上密钥是否有效
3. 重启终端后重试

### 问题2: 网络连接失败

**错误信息**：`Connection timeout` 或 `Failed to connect`

**解决方案**：
1. 检查网络连接
2. 确认Code Router平台服务是否正常
3. 如果在国内，可能需要配置代理

### 问题3: 配置文件未生效

**解决方案**：
1. 确认配置文件路径正确：`~/.claude/settings.json`
2. 检查JSON格式是否正确（使用在线JSON验证工具）
3. 重启终端使配置生效
4. 尝试删除旧配置重新创建

### 问题4: 命令未找到

**错误信息**：`command not found: claude`

**解决方案**：
```bash
# 重新安装Claude Code
npm install -g @anthropic-ai/claude-code

# 或者添加到PATH
export PATH="$PATH:$(npm bin -g)"
```

## 📊 配置对比

### Code Router vs 原生Anthropic

| 特性 | Code Router平台 | 原生Anthropic |
|------|-----------------|---------------|
| API端点 | `https://api.codemirror.codes/` | `https://api.anthropic.com/` |
| 配置键名 | `ANTHROPIC_AUTH_TOKEN` | `ANTHROPIC_API_KEY` |
| 功能完整性 | ✅ 完全支持 | ✅ 完全支持 |
| 国内访问 | ✅ 更稳定 | ⚠️ 可能需要代理 |

## 🎯 最佳实践

### 1. 安全性建议

- ❌ 不要将API密钥提交到Git仓库
- ✅ 使用环境变量管理密钥
- ✅ 定期轮换API密钥
- ✅ 为不同项目使用不同密钥（如果支持）

### 2. 性能优化

```json
{
  "env": {
    "ANTHROPIC_BASE_URL": "https://api.codemirror.codes/",
    "ANTHROPIC_AUTH_TOKEN": "你的API_KEY"
  },
  "maxTokens": 4096,
  "temperature": 0.7
}
```

### 3. 工作流程建议

```bash
# 推荐的日常工作流
cd /home/your-project    # 进入项目
claude                   # 启动Claude Code
> /init                  # 初始化项目配置
> /file main.py          # 加载主文件
> 请帮我分析这个项目     # 开始对话
```

## 📞 技术支持

### Code Router平台
- 官网：https://api.codemirror.codes
- 文档：查看平台上的帮助文档
- 支持：通过平台联系客服

### Claude Code官方
- GitHub：https://github.com/anthropics/claude-code
- 文档：https://docs.anthropic.com

## 🎉 配置完成检查清单

完成配置后，请检查以下项目：

- [ ] Node.js和npm版本正确（Node.js >= 18）
- [ ] Claude Code已安装（`claude -v`显示版本号）
- [ ] 配置文件已创建（`~/.claude/settings.json`）
- [ ] API密钥已正确填写
- [ ] API基础URL设置为：`https://api.codemirror.codes/`
- [ ] 重启终端使配置生效
- [ ] 测试命令`claude`可以正常运行
- [ ] 能够正常进行对话交互

## 📄 相关文件位置

```
/root/.claude/                    # Claude配置目录
├── settings.json                 # 主配置文件 ⭐
├── sessions/                     # 会话历史
└── cache/                        # 缓存文件

/home/Code-Router配置指南.md      # 本文档
/home/.claude/Code Router.html    # Code Router平台页面（参考）
/home/.claude/Code Router.pdf     # Code Router平台文档（参考）
```

## 💡 提示

1. **首次使用**：建议先用简单问题测试，确保配置正确
2. **长期使用**：定期查看Code Router平台的账户使用情况
3. **项目集成**：可以为每个项目创建 `.claude` 配置文件
4. **备份配置**：建议备份 `settings.json` 文件

---

**配置时间**: 2025年10月25日  
**Claude Code版本**: v2.0.27  
**平台**: Code Router (https://api.codemirror.codes)

祝你使用愉快！🚀

