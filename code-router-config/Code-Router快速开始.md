# Code Router 快速开始 🚀

## 🎯 已经配置过？直接开始使用！

> ⭐ **重要说明**：配置只需要做一次！配置完成后，API 密钥会保存在配置文件中，以后每次使用直接输入 `claude` 命令即可，不需要重复配置。

如果你之前已经配置过 Code Router，可以直接使用：

### 📁 如果要处理项目代码：

```bash
# 1. 先切换到你的项目目录
cd /home/你的项目目录

# 2. 在项目目录下启动 Claude
claude
```

**示例：**
```bash
# 假如你的项目在 /home/my-project
cd /home/my-project
claude
```

> 💡 **为什么要先切换目录？**  
> Claude 会读取当前目录下的代码文件来帮你工作。在项目目录下启动，它就能看到并操作你的项目文件。

---

### 💬 如果只是聊天提问：

```bash
# 可以在任何目录直接启动
claude

# 或继续上次对话
claude --continue
```

> ✅ **提示**：如果运行正常，说明你的配置没问题，可以直接开始使用了！不需要重新配置。

### 不确定是否配置过？快速检查：

```bash
# 检查配置文件是否存在
cat ~/.claude/settings.json
```

**如果显示了配置内容**（包含 `ANTHROPIC_BASE_URL` 和 `ANTHROPIC_AUTH_TOKEN`）：
- ✅ 说明你已经配置过了，可以直接使用 `claude` 命令

**如果提示"没有那个文件"或显示错误**：
- ❌ 说明还没有配置，请继续往下看配置步骤

---

**首次配置的用户请继续往下看** ⬇️

---

## 📋 首次配置：3步完成

### 步骤1: 获取API密钥

**详细操作：**

1. 打开浏览器，访问网址：https://api.codemirror.codes
2. 在网站上注册或登录你的账号
3. 找到"API密钥"或"API Key"选项
4. 复制你的API密钥（通常是一长串字母和数字的组合）
5. 保存好这个密钥，接下来会用到

> 💡 **提示**：API密钥就像你的账号密码一样重要，不要分享给别人！

---

### 步骤2: 运行配置脚本

**详细操作：**

1. 打开终端（Terminal）
2. 复制下面的命令，**注意要把"你的API密钥"替换成你在步骤1中获取的真实密钥**

```bash
bash /home/code-router-config/setup-code-router.sh "你的API密钥"
```

**示例：**
假如你的API密钥是 `sk-abc123xyz789`，那么完整命令应该是：
```bash
bash /home/code-router-config/setup-code-router.sh "sk-abc123xyz789"
```

3. 粘贴命令到终端
4. 按回车键（Enter）执行
5. 等待配置完成，看到成功提示

> ⚠️ **重要**：记得保留密钥两边的引号 `""`，并且把整个密钥都放在引号里面！

---

### 步骤3: 开始使用

**详细操作：**

#### 如果要处理项目代码：

1. 先切换到你的项目目录：
```bash
cd /home/你的项目目录
```

**示例：**假如你的项目文件夹在 `/home/my-python-project`
```bash
cd /home/my-python-project
```

2. 在项目目录下启动 Claude：
```bash
claude
```

3. 按回车键

4. 如果看到 Claude 的欢迎信息，说明配置成功了！

5. 现在 Claude 可以看到你项目中的代码文件，你可以让它：
   - 帮你写新代码
   - 修改现有代码
   - 解释代码功能
   - 找出代码中的问题

> 💡 **重要提示**：Claude 会在你启动它的目录下工作。所以如果要处理某个项目，一定要先 `cd` 切换到项目目录！

---

#### 如果只是随便问问题：

1. 在任何目录直接输入：
```bash
claude
```

2. 按回车键，就可以开始聊天提问了

---

> 🎉 **恭喜**：如果能成功启动，说明你已经完成了所有配置！

---

## 💡 重要提示

### ✅ 配置是一次性的！

- 刚才的配置已经保存在文件：`~/.claude/settings.json`
- **以后每次使用，直接输入 `claude` 命令即可**
- **不需要重复配置**，不需要重新输入 API 密钥
- 配置会一直有效，除非你手动删除配置文件或更换密钥

### 🔄 什么时候需要重新配置？

只有以下情况才需要重新配置：
1. API 密钥过期或更换了新密钥
2. 配置文件被删除或损坏
3. 更换了服务器或电脑

---

## 🎯 常用命令说明

配置成功后，你可以使用以下命令：

### 1. 启动 Claude 对话
```bash
claude
```
**说明**：启动 Claude Code，进入交互式对话模式

---

### 2. 查看版本信息
```bash
claude -v
```
**说明**：查看当前安装的 Claude Code 版本号  
**应该显示**：`claude-code@2.0.27` 或更新的版本号

---

### 3. 查看帮助文档
```bash
claude --help
```
**说明**：显示所有可用的命令和参数说明

---

### 4. 继续上次对话
```bash
claude --continue
```
**说明**：接着上一次的对话继续，不用重新开始

## 📖 详细文档

**配置文件夹**: `/home/code-router-config/`

- **文件夹说明**: `/home/code-router-config/README.md`
- **完整配置指南**: `/home/code-router-config/Code-Router配置指南.md`
- **配置模板**: `/home/code-router-config/settings.json.template`
- **配置脚本**: `/home/code-router-config/setup-code-router.sh`

## ⚡ 手动配置（如果脚本无法使用）

编辑文件 `~/.claude/settings.json`：

```json
{
  "env": {
    "ANTHROPIC_BASE_URL": "https://api.codemirror.codes/",
    "ANTHROPIC_AUTH_TOKEN": "你的API密钥"
  }
}
```

保存后重启终端即可使用。

## 🔧 验证配置

```bash
# 检查Claude Code版本
claude -v

# 应该输出:
# claude-code@2.0.27
```

## 💡 对话中的常用命令

当你启动 Claude 后（输入 `claude` 命令后），在对话过程中可以使用以下命令：

| 命令 | 说明 | 使用示例 |
|------|------|---------|
| `/help` | 显示帮助信息 | 直接输入 `/help` |
| `/file <filename>` | 加载指定文件内容 | `/file /home/test.py` |
| `/clear` | 清除当前对话历史 | 直接输入 `/clear` |
| `/exit` | 退出 Claude Code | 直接输入 `/exit` |

**使用方法：**
- 在 Claude 的对话界面中，直接输入这些命令
- 输入命令后按回车键执行
- 例如：想退出对话时，输入 `/exit` 然后按回车

## ⚠️ 遇到问题怎么办？

### 问题1：提示"Invalid API key"（无效的API密钥）

**现象**：启动 Claude 后输入内容，提示 `Invalid API key · Please run /login`

**解决方法：**

#### 方法A：在 Claude 中直接登录（推荐）

在 Claude 的对话界面中输入：
```
/login
```
然后按照提示输入你的 API 密钥。

---

#### 方法B：检查并修复配置文件

1. 检查配置文件是否正确：
```bash
cat ~/.claude/settings.json
```

2. 查看输出内容，确认是否包含：
   - `ANTHROPIC_BASE_URL`: `https://api.codemirror.codes/`
   - `ANTHROPIC_AUTH_TOKEN`: 你的API密钥

3. **如果没有这两项配置**，重新运行配置脚本：
```bash
bash /home/code-router-config/setup-code-router.sh "你的API密钥"
```

4. **如果有但密钥错误**，手动编辑配置文件：
```bash
nano ~/.claude/settings.json
```
修改 `ANTHROPIC_AUTH_TOKEN` 的值为正确的密钥

---

### 问题2：提示"命令未找到"或"claude: command not found"

**原因**：Claude Code 可能没有安装或安装不完整

**解决方法：**

1. 重新安装 Claude Code：
```bash
npm install -g @anthropic-ai/claude-code
```

2. 等待安装完成（可能需要几分钟）

3. 重新打开终端窗口

4. 再次尝试运行 `claude`

---

### 问题3：配置脚本运行失败

**解决方法：**

可以手动配置，按照以下步骤：

1. 创建配置目录：
```bash
mkdir -p ~/.claude
```

2. 创建并编辑配置文件：
```bash
nano ~/.claude/settings.json
```

3. 输入以下内容（记得替换成你的真实API密钥）：
```json
{
  "env": {
    "ANTHROPIC_BASE_URL": "https://api.codemirror.codes/",
    "ANTHROPIC_AUTH_TOKEN": "你的API密钥"
  }
}
```

4. 保存文件：按 `Ctrl + X`，然后按 `Y`，最后按回车

5. 重启终端，再次尝试运行 `claude`

---

## 📞 需要更多帮助？

- **完整配置指南**：`/home/code-router-config/Code-Router配置指南.md`
- **文件夹说明**：`/home/code-router-config/README.md`
- **配置模板**：`/home/code-router-config/settings.json.template`

如果以上方法都无法解决问题，请检查完整配置指南获取更多帮助信息。

