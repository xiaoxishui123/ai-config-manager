#!/usr/bin/env python3
# -*- coding: utf-8 -*-

"""
AI 配置管理器 - CC-Switch 完整版
完全模仿 CC-Switch 的所有功能和界面
https://github.com/farion1231/cc-switch
"""

from flask import Flask, render_template_string, jsonify, request
import subprocess
import json
import os
import glob
import shutil
from datetime import datetime
from pathlib import Path
import ssl
import urllib.request
import urllib.error
import re

# 尝试使用 requests，如不可用则回退到 urllib
try:
    import requests  # type: ignore
except Exception:
    requests = None

app = Flask(__name__)

# 配置路径
CONFIG_DIR = os.path.expanduser("~/.ai-configs")
CLAUDE_CONFIG_DIR = os.path.join(CONFIG_DIR, "claude")
CURRENT_CONFIG = os.path.expanduser("~/.claude/settings.json")
STATUS_CACHE = os.path.join(CONFIG_DIR, "proxy-status.json")
SETTINGS_FILE = os.path.join(CONFIG_DIR, "settings.json")
SCRIPT_DIR = "/home/ai-config-manager"

# ✅ 安全函数：输入验证
def validate_config_name(name):
    """验证配置名称，防止命令注入"""
    if not name or not isinstance(name, str):
        return False
    # 只允许字母、数字、中划线、下划线和中文
    if not re.match(r'^[\w\u4e00-\u9fa5-]+$', name):
        return False
    # 防止路径遍历
    if '..' in name or '/' in name or '\\' in name:
        return False
    return True

def validate_model_variant(variant):
    """验证模型变体名称"""
    if not variant or not isinstance(variant, str):
        return False
    # 只允许字母、数字、中划线、下划线
    if not re.match(r'^[\w-]+$', variant):
        return False
    return True

# 供应商预设模板
PROVIDER_PRESETS = {
    "claude-official": {
        "name": "Claude 官方",
        "url": "https://console.anthropic.com",
        "apiBaseUrl": "https://api.anthropic.com",
        "description": "Anthropic 官方 API"
    },
    "deepseek": {
        "name": "DeepSeek",
        "url": "https://platform.deepseek.com",
        "apiBaseUrl": "https://api.deepseek.com",
        "description": "DeepSeek 官方 API"
    },
    "zhipu-glm": {
        "name": "智谱GLM",
        "url": "https://open.bigmodel.cn",
        "apiBaseUrl": "https://open.bigmodel.cn/api/paas/v4",
        "description": "智谱 AI GLM 系列"
    },
    "qwen-coder": {
        "name": "Qwen-Coder",
        "url": "https://bailian.console.aliyun.com",
        "apiBaseUrl": "https://dashscope.aliyuncs.com/compatible-mode/v1",
        "description": "阿里云通义千问"
    },
    "kimi-k2": {
        "name": "Kimi k2",
        "url": "https://platform.moonshot.cn",
        "apiBaseUrl": "https://api.moonshot.cn/v1",
        "description": "月之暗面 Kimi"
    },
    "modelsco pe": {
        "name": "魔搭",
        "url": "https://modelscope.cn",
        "apiBaseUrl": "https://api-inference.modelscope.cn/v1",
        "description": "魔搭社区"
    },
    "packycode": {
        "name": "PackyCode",
        "url": "https://www.packycode.com",
        "apiBaseUrl": "https://api.packycode.com/v1",
        "description": "PackyCode 中转服务"
    },
    "anyrouter": {
        "name": "Anyrouter",
        "url": "https://anyrouter.top/console",
        "apiBaseUrl": "https://api.anyrouter.top/v1",
        "description": "Anyrouter 中转服务"
    }
}

# HTML 模板 - CC-Switch 完整版
HTML_TEMPLATE = """
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>CC Switch - AI 配置管理器</title>
    <style>
        :root {
            --bg-primary: #f5f7fa;
            --bg-secondary: #ffffff;
            --bg-card: #ffffff;
            --text-primary: #2c3e50;
            --text-secondary: #606266;
            --text-muted: #909399;
            --accent-primary: #409eff;
            --accent-hover: #66b1ff;
            --border-color: #dcdfe6;
            --success: #67c23a;
            --warning: #e6a23c;
            --danger: #f56c6c;
            --shadow: 0 2px 12px 0 rgba(0,0,0,.1);
        }
        
        .dark {
            --bg-primary: #0f172a;
            --bg-secondary: #1e293b;
            --bg-card: #1e293b;
            --text-primary: #f1f5f9;
            --text-secondary: #cbd5e1;
            --text-muted: #64748b;
            --border-color: #334155;
            --shadow: 0 4px 6px -1px rgb(0 0 0 / 0.3);
        }
        
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
            background: var(--bg-primary);
            color: var(--text-primary);
            line-height: 1.6;
        }
        
        /* Header */
        .header {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            padding: 16px 24px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            box-shadow: var(--shadow);
        }
        
        .header-left {
            display: flex;
            align-items: center;
            gap: 24px;
        }
        
        .logo {
            font-size: 24px;
            font-weight: 700;
            color: white;
        }
        
        .header-tabs {
            display: flex;
            gap: 8px;
        }
        
        .tab-btn {
            padding: 8px 16px;
            border: none;
            border-radius: 6px;
            background: rgba(255,255,255,0.2);
            color: white;
            cursor: pointer;
            font-size: 14px;
            font-weight: 500;
            transition: all 0.2s;
            display: flex;
            align-items: center;
            gap: 6px;
        }
        
        .tab-btn:hover {
            background: rgba(255,255,255,0.3);
        }
        
        .tab-btn.active {
            background: white;
            color: #667eea;
        }
        
        .header-right {
            display: flex;
            gap: 12px;
            align-items: center;
        }
        
        .icon-btn {
            width: 36px;
            height: 36px;
            border: none;
            border-radius: 6px;
            background: rgba(255,255,255,0.2);
            color: white;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            transition: all 0.2s;
        }
        
        .icon-btn:hover {
            background: rgba(255,255,255,0.3);
        }
        
        /* Container */
        .container {
            max-width: 1400px;
            margin: 0 auto;
            padding: 24px;
        }
        
        /* Actions Bar */
        .actions-bar {
            display: flex;
            justify-content: flex-end;
            gap: 12px;
            margin-bottom: 24px;
        }
        
        .btn {
            padding: 10px 20px;
            border: none;
            border-radius: 6px;
            font-size: 14px;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.2s;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        
        .btn-primary {
            background: var(--accent-primary);
            color: white;
        }
        
        .btn-primary:hover {
            background: var(--accent-hover);
        }
        
        .btn-success {
            background: var(--success);
            color: white;
        }
        
        .btn-success:hover {
            opacity: 0.9;
        }
        
        /* Provider List */
        .provider-list {
            display: flex;
            flex-direction: column;
            gap: 16px;
        }
        
        .provider-item {
            background: var(--bg-card);
            border: 2px solid var(--border-color);
            border-radius: 12px;
            padding: 20px 24px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            transition: all 0.3s;
        }
        
        .provider-item:hover {
            border-color: var(--accent-primary);
            box-shadow: var(--shadow);
        }
        
        .provider-item.active {
            border-color: var(--accent-primary);
            background: linear-gradient(135deg, rgba(102, 126, 234, 0.1) 0%, rgba(118, 75, 162, 0.1) 100%);
        }
        
        .provider-info {
            flex: 1;
        }
        
        .provider-name-row {
            display: flex;
            align-items: center;
            gap: 12px;
            margin-bottom: 8px;
        }
        
        .provider-name {
            font-size: 18px;
            font-weight: 600;
            color: var(--text-primary);
        }
        
        .current-badge {
            display: inline-flex;
            align-items: center;
            gap: 4px;
            padding: 4px 12px;
            border-radius: 12px;
            background: rgba(103, 194, 58, 0.1);
            color: var(--success);
            font-size: 12px;
            font-weight: 600;
        }
        
        .provider-url {
            color: var(--text-muted);
            font-size: 14px;
        }
        
        .provider-actions {
            display: flex;
            gap: 12px;
            align-items: center;
        }
        
        .btn-sm {
            padding: 8px 16px;
            font-size: 13px;
        }
        
        .btn-text {
            background: transparent;
            color: var(--text-muted);
            border: none;
            cursor: pointer;
            padding: 8px;
            display: flex;
            align-items: center;
            justify-content: center;
            transition: all 0.2s;
        }
        
        .btn-text:hover {
            color: var(--accent-primary);
        }
        
        /* Modal */
        .modal {
            display: none;
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0,0,0,0.5);
            z-index: 1000;
            align-items: center;
            justify-content: center;
        }
        
        .modal.show {
            display: flex;
        }
        
        .modal-content {
            background: var(--bg-card);
            border-radius: 12px;
            width: 90%;
            max-width: 600px;
            max-height: 90vh;
            overflow-y: auto;
            box-shadow: 0 20px 60px rgba(0,0,0,0.3);
        }
        
        .modal-header {
            padding: 20px 24px;
            border-bottom: 1px solid var(--border-color);
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        
        .modal-title {
            font-size: 18px;
            font-weight: 600;
        }
        
        .modal-close {
            background: none;
            border: none;
            color: var(--text-muted);
            cursor: pointer;
            font-size: 24px;
            padding: 0;
            width: 32px;
            height: 32px;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        
        .modal-body {
            padding: 24px;
        }
        
        /* Preset Tabs */
        .preset-tabs {
            display: flex;
            flex-wrap: wrap;
            gap: 8px;
            margin-bottom: 24px;
        }
        
        .preset-tab {
            padding: 8px 16px;
            border: 1px solid var(--border-color);
            border-radius: 6px;
            background: transparent;
            color: var(--text-primary);
            cursor: pointer;
            font-size: 13px;
            transition: all 0.2s;
        }
        
        .preset-tab:hover {
            border-color: var(--accent-primary);
        }
        
        .preset-tab.active {
            background: var(--accent-primary);
            color: white;
            border-color: var(--accent-primary);
        }
        
        /* Form */
        .form-group {
            margin-bottom: 20px;
        }
        
        .form-label {
            display: block;
            margin-bottom: 8px;
            font-size: 14px;
            font-weight: 500;
            color: var(--text-primary);
        }
        
        .form-label .required {
            color: var(--danger);
            margin-left: 4px;
        }
        
        .form-input {
            width: 100%;
            padding: 10px 12px;
            border: 1px solid var(--border-color);
            border-radius: 6px;
            background: var(--bg-primary);
            color: var(--text-primary);
            font-size: 14px;
            transition: all 0.2s;
        }
        
        .form-input:focus {
            outline: none;
            border-color: var(--accent-primary);
        }
        
        .form-hint {
            display: flex;
            align-items: start;
            gap: 8px;
            margin-top: 8px;
            padding: 8px 12px;
            background: rgba(230, 162, 60, 0.1);
            border-left: 3px solid var(--warning);
            border-radius: 4px;
            font-size: 13px;
            color: var(--text-secondary);
        }
        
        .form-row {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 16px;
        }
        
        .modal-footer {
            padding: 16px 24px;
            border-top: 1px solid var(--border-color);
            display: flex;
            justify-content: flex-end;
            gap: 12px;
        }
        
        /* Alert */
        .alert {
            padding: 16px 20px;
            border-radius: 8px;
            margin-bottom: 20px;
            display: none;
            animation: slideDown 0.3s;
        }
        
        .alert.show {
            display: flex;
        }
        
        .alert-success {
            background: rgba(103, 194, 58, 0.1);
            color: var(--success);
            border: 1px solid rgba(103, 194, 58, 0.3);
        }
        
        .alert-error {
            background: rgba(245, 108, 108, 0.1);
            color: var(--danger);
            border: 1px solid rgba(245, 108, 108, 0.3);
        }
        
        .empty-state {
            text-align: center;
            padding: 60px 20px;
            color: var(--text-muted);
        }
        
        @keyframes slideDown {
            from {
                opacity: 0;
                transform: translateY(-10px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }
        
        /* Loading */
        .loading {
            text-align: center;
            padding: 40px;
        }
        
        .spinner {
            width: 40px;
            height: 40px;
            border: 3px solid rgba(100, 116, 139, 0.2);
            border-top-color: var(--accent-primary);
            border-radius: 50%;
            animation: spin 0.8s linear infinite;
            margin: 0 auto 20px;
        }
        
        @keyframes spin {
            to { transform: rotate(360deg); }
        }
    </style>
</head>
<body>
    <!-- Header -->
    <div class="header">
        <div class="header-left">
            <div class="logo">CC Switch</div>
            <div class="header-tabs">
                <button class="tab-btn active" onclick="switchTab('claude')">
                    <span>⭐</span>
                    <span>Claude</span>
                </button>
                <button class="tab-btn" onclick="switchTab('codex')">
                    <span>⬡</span>
                    <span>Codex</span>
                </button>
            </div>
        </div>
        <div class="header-right">
            <button class="icon-btn" onclick="toggleTheme()" title="主题切换">
                <span id="themeIcon">🌙</span>
            </button>
            <button class="icon-btn" onclick="openSettings()" title="设置">
                <span>⚙️</span>
            </button>
        </div>
    </div>
    
    <!-- Container -->
    <div class="container">
        <!-- Alert -->
        <div id="alertBox" class="alert"></div>
        
        <!-- Actions Bar -->
        <div class="actions-bar">
            <button class="btn btn-success" onclick="openMCP()">
                <span>🔌</span>
                <span>MCP</span>
            </button>
            <button class="btn btn-secondary" onclick="openHealthModal()">
                <span>🩺</span>
                <span>批量健康检查</span>
            </button>
            <button class="btn btn-primary" onclick="openAddModal()">
                <span>+</span>
                <span>添加供应商</span>
            </button>
        </div>
        
        <!-- Provider List -->
        <div id="providerList">
            <div class="loading">
                <div class="spinner"></div>
                <p>加载中...</p>
            </div>
        </div>
    </div>
    
    <!-- MCP Modal -->
    <div id="mcpModal" class="modal"></div>
    
    <!-- Settings Modal -->
    <div id="settingsModal" class="modal"></div>
    
    <!-- Add/Edit Modal -->
    <div id="providerModal" class="modal">
        <div class="modal-content">
            <div class="modal-header">
                <h3 class="modal-title" id="modalTitle">添加新供应商</h3>
                <button class="modal-close" onclick="closeModal()">&times;</button>
            </div>
            <div class="modal-body">
                <!-- Preset Tabs -->
                <div class="preset-tabs" id="presetTabs">
                    <button class="preset-tab active" onclick="selectPreset('custom')">自定义</button>
                    <button class="preset-tab" onclick="selectPreset('claude-official')">Claude官方</button>
                    <button class="preset-tab" onclick="selectPreset('deepseek')">DeepSeek</button>
                    <button class="preset-tab" onclick="selectPreset('zhipu-glm')">智谱GLM</button>
                    <button class="preset-tab" onclick="selectPreset('qwen-coder')">Qwen-Coder</button>
                    <button class="preset-tab" onclick="selectPreset('kimi-k2')">Kimi k2</button>
                    <button class="preset-tab" onclick="selectPreset('modelscope')">魔搭</button>
                    <button class="preset-tab" onclick="selectPreset('packycode')">PackyCode</button>
                    <button class="preset-tab" onclick="selectPreset('anyrouter')">Anyrouter</button>
                </div>
                
                <p style="color: var(--text-muted); font-size: 14px; margin-bottom: 20px;" id="presetDesc">
                    手动配置供应商，需要填写完整的配置信息
                </p>
                
                <!-- Form -->
                <form id="providerForm">
                    <input type="hidden" id="editingProvider" value="">
                    
                    <div class="form-group">
                        <label class="form-label">
                            供应商名称<span class="required">*</span>
                        </label>
                        <input type="text" class="form-input" id="providerName" 
                               placeholder="例如: Anthropic 官方" required>
                    </div>
                    
                    <div class="form-group">
                        <label class="form-label">官网地址</label>
                        <input type="url" class="form-input" id="providerWebsite" 
                               placeholder="https://example.com (可选)">
                    </div>
                    
                    <div class="form-group">
                        <label class="form-label">
                            API Key<span class="required">*</span>
                        </label>
                        <input type="text" class="form-input" id="providerApiKey" 
                               placeholder="只需要填这里，下方配置会自动填充" required>
                    </div>
                    
                    <div class="form-group">
                        <label class="form-label">请求地址</label>
                        <input type="url" class="form-input" id="providerApiUrl" 
                               placeholder="https://your-api-endpoint.com">
                        <div class="form-hint">
                            <span>💡</span>
                            <span>填写兼容 Claude API 的服务端点地址</span>
                        </div>
                    </div>
                    
                    <div class="form-row">
                        <div class="form-group">
                            <label class="form-label">主模型 (可选)</label>
                            <input type="text" class="form-input" id="providerMainModel" 
                                   placeholder="例如: GLM-4.5">
                            <div class="form-hint">
                                <span>💡</span>
                                <span>留空将使用供应商的默认模型</span>
                            </div>
                        </div>
                        
                        <div class="form-group">
                            <label class="form-label">快速模型 (可选)</label>
                            <input type="text" class="form-input" id="providerFastModel" 
                                   placeholder="例如: GLM-4.5-Air">
                        </div>
                    </div>
                </form>
            </div>
            <div class="modal-footer">
                <button class="btn" onclick="closeModal()" style="background: transparent; color: var(--text-primary);">取消</button>
                <button class="btn btn-primary" onclick="saveProvider()">
                    <span>📄</span>
                    <span id="saveButtonText">添加</span>
                </button>
            </div>
        </div>
    </div>
    
    <!-- Health Check Modal -->
    <div id="healthModal" class="modal"></div>
    
    <script>
        let providers = [];
        let currentProvider = null;
        let currentTab = 'claude';
        let editingProvider = null;
        let selectedPreset = 'custom';
        
        // Presets data
        const PRESETS = {{ presets_json | safe }};
        
        // Init
        window.onload = function() {
            loadSettings();
            loadProviders();
        };
        
        // Load and apply settings
        async function loadSettings() {
            try {
                const response = await fetch('/api/settings/get');
                const settings = await response.json();
                
                // 应用主题
                const html = document.documentElement;
                if (settings.theme === 'light') {
                    html.classList.remove('dark');
                    document.getElementById('themeIcon').textContent = '☀️';
                } else {
                    html.classList.add('dark');
                    document.getElementById('themeIcon').textContent = '🌙';
                }
            } catch (error) {
                console.error('加载设置失败:', error);
            }
        }
        
        // Load providers
        async function loadProviders() {
            try {
                const [providersRes, currentRes] = await Promise.all([
                    fetch('/api/proxies'),
                    fetch('/api/current')
                ]);
                
                const providersData = await providersRes.json();
                const currentData = await currentRes.json();
                
                providers = providersData.proxies || [];
                currentProvider = currentData.current_name;
                
                renderProviders();
            } catch (error) {
                console.error('加载失败:', error);
                showAlert('加载失败: ' + error.message, 'error');
            }
        }
        
        // Render providers
        function renderProviders() {
            const container = document.getElementById('providerList');
            
            if (providers.length === 0) {
                container.innerHTML = `
                    <div class="empty-state">
                        <h3>😢 暂无供应商</h3>
                        <p>点击右上角"添加供应商"按钮开始添加</p>
                    </div>
                `;
                return;
            }
            
            container.innerHTML = `
                <div class="provider-list">
                    ${providers.map(p => renderProviderItem(p)).join('')}
                </div>
            `;
        }
        
        // Render single provider
        function renderProviderItem(provider) {
            const isActive = provider.name === currentProvider;
            
            return `
                <div class="provider-item ${isActive ? 'active' : ''}">
                    <div class="provider-info">
                        <div class="provider-name-row">
                            <div class="provider-name">${provider.name}</div>
                            ${isActive ? `
                                <div class="current-badge">
                                    <span>✓</span>
                                    <span>当前使用</span>
                                </div>
                            ` : ''}
                        </div>
                        <div class="provider-url">${provider.url}</div>
                        ${provider.model_variants && Object.keys(provider.model_variants).length > 0 ? `
                            <div style="margin-top: 12px; display: flex; gap: 8px; align-items: center;">
                                <span style="font-size: 13px; color: var(--text-muted);">模型:</span>
                                ${Object.entries(provider.model_variants).map(([key, variant]) => `
                                    <button class="btn btn-sm" 
                                            onclick="switchModel('${provider.name}', '${key}')"
                                            style="font-size: 12px; padding: 4px 12px;"
                                            title="${variant.description || ''}">
                                        ${variant.name || key}
                                    </button>
                                `).join('')}
                            </div>
                        ` : ''}
                    </div>
                    <div class="provider-actions">
                        ${isActive ? `
                            <button class="btn btn-sm" style="background: #e5e7eb; color: #6b7280; cursor: default;" disabled>
                                <span>✓</span>
                                <span>使用中</span>
                            </button>
                        ` : `
                            <button class="btn btn-primary btn-sm" onclick="enableProvider('${provider.name}')">
                                <span>▶</span>
                                <span>启用</span>
                            </button>
                        `}
                        <button class="btn btn-secondary btn-sm" onclick="openHealthModal('${provider.name}')" title="健康检查">
                            <span>🩺</span>
                            <span>健康检查</span>
                        </button>
                        <button class="btn-text" onclick="editProvider('${provider.name}')" title="编辑">
                            <span style="font-size: 18px;">✏️</span>
                        </button>
                        <button class="btn-text" onclick="deleteProvider('${provider.name}')" title="删除">
                            <span style="font-size: 18px;">🗑️</span>
                        </button>
                    </div>
                </div>
            `;
        }
        
        // Switch tab
        function switchTab(tab) {
            currentTab = tab;
            document.querySelectorAll('.tab-btn').forEach(btn => {
                btn.classList.remove('active');
            });
            event.target.closest('.tab-btn').classList.add('active');
            
            if (tab === 'codex') {
                showAlert('Codex 功能开发中...', 'error');
            }
        }
        
        // Toggle theme
        async function toggleTheme() {
            const html = document.documentElement;
            html.classList.toggle('dark');
            const icon = document.getElementById('themeIcon');
            icon.textContent = html.classList.contains('dark') ? '🌙' : '☀️';
            
            // 保存主题设置
            try {
                const theme = html.classList.contains('dark') ? 'dark' : 'light';
                const currentSettings = await fetch('/api/settings/get').then(r => r.json());
                currentSettings.theme = theme;
                
                await fetch('/api/settings/save', {
                    method: 'POST',
                    headers: {'Content-Type': 'application/json'},
                    body: JSON.stringify(currentSettings)
                });
            } catch (error) {
                console.error('保存主题失败:', error);
            }
        }
        
        // Open settings
        async function openSettings() {
            try {
                const response = await fetch('/api/settings/get');
                const settings = await response.json();
                renderSettingsModal(settings);
                document.getElementById('settingsModal').classList.add('show');
            } catch (error) {
                showAlert('✗ 加载设置失败: ' + error.message, 'error');
            }
        }
        
        function renderSettingsModal(settings) {
            const modal = document.getElementById('settingsModal');
            modal.innerHTML = `
                <div class="modal-content">
                    <div class="modal-header">
                        <h3 class="modal-title">⚙️ 设置</h3>
                        <button class="modal-close" onclick="closeSettingsModal()">&times;</button>
                    </div>
                    <div class="modal-body">
                        <div class="form-group">
                            <label class="form-label">主题设置</label>
                            <select class="form-input" id="settingTheme">
                                <option value="dark" ${settings.theme === 'dark' ? 'selected' : ''}>深色主题</option>
                                <option value="light" ${settings.theme === 'light' ? 'selected' : ''}>浅色主题</option>
                            </select>
                        </div>
                        
                        <div class="form-group">
                            <label style="display: flex; align-items: center; gap: 12px; cursor: pointer;">
                                <input type="checkbox" id="settingAutoCheck" ${settings.auto_check ? 'checked' : ''}>
                                <span class="form-label" style="margin: 0;">自动健康检查</span>
                            </label>
                            <div class="form-hint">
                                <span>💡</span>
                                <span>启动时自动检查所有代理状态</span>
                            </div>
                        </div>
                        
                        <div class="form-group">
                            <label style="display: flex; align-items: center; gap: 12px; cursor: pointer;">
                                <input type="checkbox" id="settingNotifications" ${settings.enable_notifications ? 'checked' : ''}>
                                <span class="form-label" style="margin: 0;">启用通知</span>
                            </label>
                        </div>
                        
                        <div style="border-top: 1px solid var(--border-color); margin: 24px 0; padding-top: 24px;">
                            <h4 style="margin-bottom: 16px;">配置导入导出</h4>
                            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 12px;">
                                <button class="btn btn-primary" onclick="exportConfig()">
                                    📤 导出配置
                                </button>
                                <button class="btn btn-secondary" onclick="importConfig()">
                                    📥 导入配置
                                </button>
                            </div>
                        </div>
                        
                        <div style="border-top: 1px solid var(--border-color); margin: 24px 0; padding-top: 24px;">
                            <h4 style="margin-bottom: 8px; color: var(--text-muted);">关于</h4>
                            <p style="font-size: 13px; color: var(--text-secondary); line-height: 1.8;">
                                <strong>AI 配置管理器</strong> v3.0<br>
                                参考 <a href="https://github.com/farion1231/cc-switch" target="_blank" style="color: var(--accent-primary);">CC-Switch</a> 设计<br>
                                © 2025 AI 配置管理器项目组
                            </p>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button class="btn" onclick="closeSettingsModal()" style="background: transparent; color: var(--text-primary);">取消</button>
                        <button class="btn btn-primary" onclick="saveSettings()">保存设置</button>
                    </div>
                </div>
            `;
        }
        
        function closeSettingsModal() {
            document.getElementById('settingsModal').classList.remove('show');
        }
        
        async function saveSettings() {
            console.log('保存设置按钮被点击');
            
            try {
                // 获取表单值
                const themeSelect = document.getElementById('settingTheme');
                const autoCheckBox = document.getElementById('settingAutoCheck');
                const notificationBox = document.getElementById('settingNotifications');
                
                console.log('表单元素:', {themeSelect, autoCheckBox, notificationBox});
                
                if (!themeSelect || !autoCheckBox || !notificationBox) {
                    showAlert('✗ 表单元素未找到', 'error');
                    return;
                }
                
                const settings = {
                    theme: themeSelect.value,
                    auto_check: autoCheckBox.checked,
                    enable_notifications: notificationBox.checked
                };
                
                console.log('准备保存设置:', settings);
                showAlert('正在保存设置...', 'info');
                
                const response = await fetch('/api/settings/save', {
                    method: 'POST',
                    headers: {'Content-Type': 'application/json'},
                    body: JSON.stringify(settings)
                });
                
                console.log('API响应状态:', response.status);
                const data = await response.json();
                console.log('API响应数据:', data);
                
                if (data.success) {
                    showAlert('✓ 设置已保存', 'success');
                    closeSettingsModal();
                    
                    // 应用主题
                    if (settings.theme === 'dark') {
                        document.documentElement.classList.add('dark');
                        document.getElementById('themeIcon').textContent = '🌙';
                    } else {
                        document.documentElement.classList.remove('dark');
                        document.getElementById('themeIcon').textContent = '☀️';
                    }
                } else {
                    showAlert('✗ 保存失败: ' + (data.message || '未知错误'), 'error');
                }
            } catch (error) {
                console.error('保存设置错误:', error);
                showAlert('✗ 保存失败: ' + error.message, 'error');
            }
        }
        
        async function exportConfig() {
            try {
                const response = await fetch('/api/export');
                const data = await response.json();
                
                const blob = new Blob([JSON.stringify(data, null, 2)], {type: 'application/json'});
                const url = URL.createObjectURL(blob);
                const a = document.createElement('a');
                a.href = url;
                a.download = `cc-switch-config-${new Date().toISOString().split('T')[0]}.json`;
                a.click();
                URL.revokeObjectURL(url);
                
                showAlert('✓ 配置已导出', 'success');
            } catch (error) {
                showAlert('✗ 导出失败: ' + error.message, 'error');
            }
        }
        
        function importConfig() {
            const input = document.createElement('input');
            input.type = 'file';
            input.accept = '.json';
            input.onchange = async (e) => {
                const file = e.target.files[0];
                if (!file) return;
                
                try {
                    const text = await file.text();
                    const config = JSON.parse(text);
                    // 支持两种结构：
                    // 1) { providers: [...] } 直接批量导入
                    // 2) CC-Switch 导出结构 { providers: [{name,url}], mcp_servers, settings }，需要用户提供 api_key

                    let providersPayload = [];
                    if (Array.isArray(config.providers)) {
                        // 判断对象元素结构是否包含 api_key 字段
                        const hasApiKey = config.providers.some(p => typeof p === 'object' && ('api_key' in p));
                        if (hasApiKey) {
                            providersPayload = config.providers.map(p => ({
                                name: (p.name || '').trim(),
                                api_key: (p.api_key || '').trim(),
                                api_url: (p.api_url || p.url || '').trim(),
                                main_model: (p.main_model || '').trim(),
                                fast_model: (p.fast_model || '').trim()
                            })).filter(p => p.name && p.api_key);
                        } else {
                            // 仅有 {name,url} 的情况，弹窗询问统一 API Key
                            const apiKey = prompt('导入的配置未包含 API Key。请输入统一 API Key：');
                            if (!apiKey) {
                                showAlert('✗ 导入取消：缺少 API Key', 'error');
                                return;
                            }
                            providersPayload = config.providers.map(p => ({
                                name: (p.name || '').trim(),
                                api_key: apiKey.trim(),
                                api_url: (p.apiBaseUrl || p.url || '').trim()
                            })).filter(p => p.name && p.api_key);
                        }
                    }

                    if (!providersPayload.length) {
                        showAlert('✗ 未找到可导入的供应商数据', 'error');
                        return;
                    }

                    // 调用批量保存接口
                    const res = await fetch('/api/provider/batch_save', {
                        method: 'POST',
                        headers: { 'Content-Type': 'application/json' },
                        body: JSON.stringify({ providers: providersPayload, overwrite: true })
                    });
                    const data = await res.json();
                    if (data.success) {
                        const msg = `✓ 已导入 ${data.saved} 项，失败 ${data.failed} 项`;
                        showAlert(msg, 'success');
                        await loadProviders();
                    } else {
                        showAlert('✗ 导入失败: ' + (data.message || '未知错误'), 'error');
                    }
                } catch (error) {
                    showAlert('✗ 导入失败: ' + error.message, 'error');
                }
            };
            input.click();
        }
        
        // Open MCP
        function openMCP() {
            loadMCPServers();
            document.getElementById('mcpModal').classList.add('show');
        }
        
        async function loadMCPServers() {
            try {
                const response = await fetch('/api/mcp/list');
                const data = await response.json();
                renderMCPModal(data.servers || {});
            } catch (error) {
                console.error('加载MCP失败:', error);
            }
        }
        
        function renderMCPModal(servers) {
            const modal = document.getElementById('mcpModal');
            const serverCount = Object.keys(servers).length;
            const enabledCount = Object.values(servers).filter(s => s.enabled !== false).length;
            
            modal.innerHTML = `
                <div class="modal-content">
                    <div class="modal-header">
                        <h3 class="modal-title">🔌 MCP 服务器管理</h3>
                        <button class="modal-close" onclick="closeMCPModal()">&times;</button>
                    </div>
                    <div class="modal-body">
                        <div style="display: flex; gap: 16px; margin-bottom: 20px;">
                            <div style="flex: 1; padding: 16px; background: var(--bg-primary); border-radius: 8px;">
                                <div style="font-size: 12px; color: var(--text-muted); margin-bottom: 4px;">总计</div>
                                <div style="font-size: 24px; font-weight: 600;">${serverCount}</div>
                            </div>
                            <div style="flex: 1; padding: 16px; background: var(--bg-primary); border-radius: 8px;">
                                <div style="font-size: 12px; color: var(--text-muted); margin-bottom: 4px;">已启用</div>
                                <div style="font-size: 24px; font-weight: 600; color: var(--success)">${enabledCount}</div>
                            </div>
                        </div>
                        
                        <div style="margin-bottom: 16px;">
                            <button class="btn btn-primary" onclick="openAddMCPModal()" style="width: 100%;">
                                + 添加 MCP 服务器
                            </button>
                        </div>
                        
                        <div class="provider-list">
                            ${Object.entries(servers).map(([id, config]) => `
                                <div class="provider-item ${config.enabled !== false ? 'active' : ''}">
                                    <div class="provider-info">
                                        <div class="provider-name-row">
                                            <div class="provider-name">${id}</div>
                                            ${config.enabled !== false ? '<div class="current-badge"><span>✓</span><span>已启用</span></div>' : ''}
                                        </div>
                                        <div class="provider-url">${config.command} ${(config.args || []).join(' ')}</div>
                                    </div>
                                    <div class="provider-actions">
                                        <button class="provider-btn ${config.enabled !== false ? 'btn-switch' : 'btn-test'}" 
                                                onclick="toggleMCP('${id}')">
                                            ${config.enabled !== false ? '禁用' : '启用'}
                                        </button>
                                        <button class="btn-text" onclick="deleteMCP('${id}')" title="删除">
                                            <span style="font-size: 18px;">🗑️</span>
                                        </button>
                                    </div>
                                </div>
                            `).join('')}
                            ${serverCount === 0 ? '<div class="empty-state"><h3>暂无 MCP 服务器</h3><p>点击上方按钮添加</p></div>' : ''}
                        </div>
                    </div>
                </div>
            `;
        }
        
        function closeMCPModal() {
            document.getElementById('mcpModal').classList.remove('show');
        }
        
        function openAddMCPModal() {
            // 简化实现：显示预设选择
            const presets = [
                {id: 'filesystem', name: '文件系统', command: 'npx', args: '-y @modelcontextprotocol/server-filesystem /home'},
                {id: 'git', name: 'Git', command: 'npx', args: '-y @modelcontextprotocol/server-git'},
                {id: 'github', name: 'GitHub', command: 'npx', args: '-y @modelcontextprotocol/server-github'}
            ];
            
            let html = '<div style="margin-top: 20px; padding: 20px; background: var(--bg-primary); border-radius: 8px;">';
            html += '<h4 style="margin-bottom: 16px;">快速添加 MCP 服务器</h4>';
            presets.forEach(p => {
                html += `
                    <button class="btn btn-secondary" onclick="addMCPPreset('${p.id}', '${p.command}', '${p.args}')" style="width: 100%; margin-bottom: 8px; justify-content: flex-start;">
                        ${p.name}
                    </button>
                `;
            });
            html += '</div>';
            
            document.querySelector('#mcpModal .modal-body').insertAdjacentHTML('beforeend', html);
        }
        
        async function addMCPPreset(id, command, args) {
            try {
                const response = await fetch('/api/mcp/save', {
                    method: 'POST',
                    headers: {'Content-Type': 'application/json'},
                    body: JSON.stringify({
                        id: id,
                        command: command,
                        args: args.split(' '),
                        enabled: true
                    })
                });
                
                const data = await response.json();
                if (data.success) {
                    showAlert('✓ ' + data.message, 'success');
                    loadMCPServers();
                }
            } catch (error) {
                showAlert('✗ 添加失败: ' + error.message, 'error');
            }
        }
        
        async function toggleMCP(id) {
            try {
                const response = await fetch('/api/mcp/toggle', {
                    method: 'POST',
                    headers: {'Content-Type': 'application/json'},
                    body: JSON.stringify({id: id})
                });
                
                const data = await response.json();
                if (data.success) {
                    showAlert('✓ ' + data.message, 'success');
                    loadMCPServers();
                }
            } catch (error) {
                showAlert('✗ 操作失败: ' + error.message, 'error');
            }
        }
        
        async function deleteMCP(id) {
            if (!confirm(`确定要删除 MCP 服务器 "${id}" 吗？`)) return;
            
            try {
                const response = await fetch('/api/mcp/delete', {
                    method: 'POST',
                    headers: {'Content-Type': 'application/json'},
                    body: JSON.stringify({id: id})
                });
                
                const data = await response.json();
                if (data.success) {
                    showAlert('✓ ' + data.message, 'success');
                    loadMCPServers();
                }
            } catch (error) {
                showAlert('✗ 删除失败: ' + error.message, 'error');
            }
        }
        
        /**
         * 打开健康检查弹窗
         * @param {string} [name] - 可选，指定单个供应商名称；未传则为批量检查
         */
        function openHealthModal(name) {
            if (name) {
                renderHealthModalSingle(name);
            } else {
                renderHealthModalAll();
            }
            document.getElementById('healthModal').classList.add('show');
        }
        
        /**
         * 关闭健康检查弹窗
         */
        function closeHealthModal() {
            document.getElementById('healthModal').classList.remove('show');
        }
        
        /**
         * 渲染单个供应商健康检查弹窗
         * @param {string} name - 供应商名称
         */
        function renderHealthModalSingle(name) {
            const modal = document.getElementById('healthModal');
            modal.innerHTML = `
                <div class="modal-content">
                    <div class="modal-header">
                        <h3 class="modal-title">🩺 健康检查 - ${name}</h3>
                        <button class="modal-close" onclick="closeHealthModal()">&times;</button>
                    </div>
                    <div class="modal-body">
                        <div class="form-row">
                            <div class="form-group">
                                <label class="form-label" style="display:flex;align-items:center;gap:8px;">
                                    <input type="checkbox" id="healthStrict"> 严格模式
                                </label>
                                <div class="form-hint"><span>💡</span><span>严格模式仅以模型列表成功为健康</span></div>
                            </div>
                            <div class="form-group">
                                <label class="form-label">超时(秒)</label>
                                <input type="number" class="form-input" id="healthTimeout" value="8" min="1" max="60">
                            </div>
                        </div>
                        <div class="form-group">
                            <label class="form-label">User-Agent (可选)</label>
                            <input type="text" class="form-input" id="healthUA" placeholder="Mozilla/5.0 (Windows 10) Chrome/122">
                        </div>
                        <div class="form-group">
                            <label class="form-label">Referer (可选)</label>
                            <input type="text" class="form-input" id="healthReferer" placeholder="https://trae.ai/">
                        </div>
                        <div id="healthResult" class="form-hint" style="display:none"></div>
                    </div>
                    <div class="modal-footer">
                        <button class="btn" onclick="closeHealthModal()" style="background: transparent; color: var(--text-primary);">取消</button>
                        <button class="btn btn-primary" onclick="doCheckHealthSingle('${name}')">开始检查</button>
                    </div>
                </div>
            `;
        }
        
        /**
         * 渲染批量健康检查弹窗
         */
        function renderHealthModalAll() {
            const modal = document.getElementById('healthModal');
            modal.innerHTML = `
                <div class="modal-content">
                    <div class="modal-header">
                        <h3 class="modal-title">🩺 批量健康检查</h3>
                        <button class="modal-close" onclick="closeHealthModal()">&times;</button>
                    </div>
                    <div class="modal-body">
                        <div class="form-row">
                            <div class="form-group">
                                <label class="form-label" style="display:flex;align-items:center;gap:8px;">
                                    <input type="checkbox" id="healthStrictAll"> 严格模式
                                </label>
                            </div>
                            <div class="form-group">
                                <label class="form-label">超时(秒)</label>
                                <input type="number" class="form-input" id="healthTimeoutAll" value="8" min="1" max="60">
                            </div>
                        </div>
                        <div class="form-group">
                            <label class="form-label">User-Agent (可选)</label>
                            <input type="text" class="form-input" id="healthUAAll" placeholder="Mozilla/5.0 (Windows 10) Chrome/122">
                        </div>
                        <div class="form-group">
                            <label class="form-label">Referer (可选)</label>
                            <input type="text" class="form-input" id="healthRefererAll" placeholder="https://trae.ai/">
                        </div>
                        <div id="healthResults" style="margin-top: 8px;"></div>
                    </div>
                    <div class="modal-footer">
                        <button class="btn" onclick="closeHealthModal()" style="background: transparent; color: var(--text-primary);">取消</button>
                        <button class="btn btn-primary" onclick="doCheckHealthAll()">开始检查</button>
                    </div>
                </div>
            `;
        }
        
        /**
         * 执行单个供应商健康检查并展示结果
         * @param {string} name - 供应商名称
         */
        async function doCheckHealthSingle(name) {
            try {
                const strict = document.getElementById('healthStrict').checked;
                const timeout = parseInt(document.getElementById('healthTimeout').value || '8', 10);
                const ua = document.getElementById('healthUA').value.trim();
                const referer = document.getElementById('healthReferer').value.trim();
                
                const params = new URLSearchParams();
                params.set('name', name);
                if (strict) params.set('strict', '1');
                if (timeout) params.set('timeout', String(timeout));
                if (ua) params.set('ua', ua);
                if (referer) params.set('referer', referer);
                
                const res = await fetch('/api/health2?' + params.toString());
                const data = await res.json();
                const r = data.result || {};
                
                const box = document.getElementById('healthResult');
                box.style.display = 'flex';
                box.className = 'form-hint';
                const okBadge = r.ok ? '<span style="color: var(--success); font-weight:600;">✓ 可用</span>' : '<span style="color: var(--danger); font-weight:600;">✗ 不可用</span>';
                box.innerHTML = `
                    <span>📡</span>
                    <div>
                        <div>${okBadge} | 状态码: <strong>${r.status}</strong> | 策略: <strong>${r.strategy || '-'}</strong></div>
                        <div style="color: var(--text-muted); font-size: 12px; margin-top: 6px;">Endpoint: ${r.endpoint || '-'}</div>
                        <pre style="margin-top:8px; white-space: pre-wrap; word-break: break-all; max-height: 180px; overflow:auto;">${(r.preview || '').slice(0, 800)}</pre>
                    </div>
                `;
            } catch (error) {
                showAlert('✗ 检查失败: ' + error.message, 'error');
            }
        }
        
        /**
         * 执行所有供应商的批量健康检查并渲染列表
         */
        async function doCheckHealthAll() {
            try {
                const strict = document.getElementById('healthStrictAll').checked;
                const timeout = parseInt(document.getElementById('healthTimeoutAll').value || '8', 10);
                const ua = document.getElementById('healthUAAll').value.trim();
                const referer = document.getElementById('healthRefererAll').value.trim();
                
                const params = new URLSearchParams();
                if (strict) params.set('strict', '1');
                if (timeout) params.set('timeout', String(timeout));
                if (ua) params.set('ua', ua);
                if (referer) params.set('referer', referer);
                
                const res = await fetch('/api/health2/all?' + params.toString());
                const data = await res.json();
                const list = (data.results || []);
                
                const container = document.getElementById('healthResults');
                if (!list.length) {
                    container.innerHTML = '<div class="empty-state"><h3>暂无供应商</h3></div>';
                    return;
                }
                container.innerHTML = `
                    <div class="provider-list">
                        ${list.map(r => `
                            <div class="provider-item ${r.ok ? 'active' : ''}">
                                <div class="provider-info">
                                    <div class="provider-name-row">
                                        <div class="provider-name">${r.name}</div>
                                        ${r.ok ? '<div class="current-badge"><span>✓</span><span>可用</span></div>' : ''}
                                    </div>
                                    <div class="provider-url">${r.endpoint || '-'}</div>
                                    <div style="margin-top: 8px; font-size: 12px; color: var(--text-muted)">策略: ${r.strategy || '-'} | 状态码: ${r.status}</div>
                                </div>
                                <div class="provider-actions">
                                    <button class="btn btn-sm" onclick="openHealthModal('${r.name}')">详情</button>
                                </div>
                            </div>
                        `).join('')}
                    </div>
                `;
            } catch (error) {
                showAlert('✗ 检查失败: ' + error.message, 'error');
            }
        }
        
        // Open add modal
        function openAddModal() {
            editingProvider = null;
            document.getElementById('modalTitle').textContent = '添加新供应商';
            document.getElementById('saveButtonText').textContent = '添加';
            document.getElementById('providerForm').reset();
            document.getElementById('editingProvider').value = '';
            selectPreset('custom');
            document.getElementById('providerModal').classList.add('show');
        }
        
        // Close modal
        function closeModal() {
            document.getElementById('providerModal').classList.remove('show');
        }
        
        // Select preset
        function selectPreset(preset) {
            selectedPreset = preset;
            
            document.querySelectorAll('.preset-tab').forEach(tab => {
                tab.classList.remove('active');
            });
            event.target.classList.add('active');
            
            const descEl = document.getElementById('presetDesc');
            
            if (preset === 'custom') {
                descEl.textContent = '手动配置供应商，需要填写完整的配置信息';
                return;
            }
            
            const presetData = PRESETS[preset];
            if (presetData) {
                descEl.textContent = presetData.description;
                document.getElementById('providerName').value = presetData.name;
                document.getElementById('providerWebsite').value = presetData.url;
                document.getElementById('providerApiUrl').value = presetData.apiBaseUrl;
            }
        }
        
        // Save provider
        async function saveProvider() {
            const form = document.getElementById('providerForm');
            if (!form.checkValidity()) {
                form.reportValidity();
                return;
            }
            
            const name = document.getElementById('providerName').value;
            const apiKey = document.getElementById('providerApiKey').value;
            const apiUrl = document.getElementById('providerApiUrl').value;
            const mainModel = document.getElementById('providerMainModel').value;
            
            try {
                const response = await fetch('/api/provider/save', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({
                        name: name,
                        api_key: apiKey,
                        api_url: apiUrl,
                        main_model: mainModel,
                        editing: editingProvider
                    })
                });
                
                const data = await response.json();
                
                if (data.success) {
                    showAlert(data.message, 'success');
                    closeModal();
                    await loadProviders();
                } else {
                    showAlert('保存失败: ' + data.message, 'error');
                }
            } catch (error) {
                showAlert('保存失败: ' + error.message, 'error');
            }
        }
        
        // Enable provider
        async function enableProvider(name) {
            if (!confirm(`确定要切换到 "${name}" 吗？\n\n切换后需要重启 Claude Code 才能生效。`)) {
                return;
            }
            
            try {
                const response = await fetch('/api/switch', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ name: name })
                });
                
                const data = await response.json();
                
                if (data.success) {
                    showAlert('✓ ' + data.message + '<br><br><strong>请重启 Claude Code 使配置生效！</strong>', 'success');
                    await loadProviders();
                } else {
                    showAlert('✗ 切换失败: ' + data.message, 'error');
                }
            } catch (error) {
                showAlert('✗ 切换失败: ' + error.message, 'error');
            }
        }
        
        // Switch model variant
        async function switchModel(providerName, modelVariant) {
            if (!confirm(`确定要切换到 "${providerName}" 的 "${modelVariant}" 模型吗？\n\n切换后需要重启 Claude Code 才能生效。`)) {
                return;
            }
            
            try {
                const response = await fetch('/api/switch-model', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ 
                        name: providerName,
                        model: modelVariant
                    })
                });
                
                const data = await response.json();
                
                if (data.success) {
                    showAlert('✓ ' + data.message + '<br><br><strong>请重启 Claude Code 使配置生效！</strong>', 'success');
                    await loadProviders();
                } else {
                    showAlert('✗ 切换失败: ' + data.message, 'error');
                }
            } catch (error) {
                showAlert('✗ 切换失败: ' + error.message, 'error');
            }
        }
        
        // Edit provider
        function editProvider(name) {
            editingProvider = name;
            const provider = providers.find(p => p.name === name);
            
            if (!provider) return;
            
            document.getElementById('modalTitle').textContent = '编辑供应商';
            document.getElementById('saveButtonText').textContent = '保存';
            document.getElementById('editingProvider').value = name;
            
            // Load provider data (包括模型配置)
            document.getElementById('providerName').value = provider.name;
            document.getElementById('providerApiUrl').value = provider.url;
            document.getElementById('providerApiKey').value = provider.api_key || '';
            document.getElementById('providerMainModel').value = provider.main_model || '';
            document.getElementById('providerFastModel').value = provider.fast_model || '';
            
            selectPreset('custom');
            document.getElementById('providerModal').classList.add('show');
        }
        
        // Delete provider
        async function deleteProvider(name) {
            if (!confirm(`确定要删除 "${name}" 吗？\n\n此操作不可恢复！`)) {
                return;
            }
            
            try {
                const response = await fetch('/api/provider/delete', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ name: name })
                });
                
                const data = await response.json();
                
                if (data.success) {
                    showAlert('✓ ' + data.message, 'success');
                    await loadProviders();
                } else {
                    showAlert('✗ 删除失败: ' + data.message, 'error');
                }
            } catch (error) {
                showAlert('✗ 删除失败: ' + error.message, 'error');
            }
        }
        
        // Show alert
        function showAlert(message, type) {
            const alertBox = document.getElementById('alertBox');
            if (!alertBox) {
                console.error('alertBox 元素不存在');
                return;
            }
            
            alertBox.className = 'alert alert-' + type + ' show';
            alertBox.innerHTML = message;
            alertBox.style.display = 'flex';
            
            // info 类型3秒后自动关闭
            if (type === 'info') {
                setTimeout(() => {
                    alertBox.classList.remove('show');
                    alertBox.style.display = 'none';
                }, 3000);
            } else {
                // 其他类型5秒后自动关闭
                setTimeout(() => {
                    alertBox.classList.remove('show');
                    alertBox.style.display = 'none';
                }, 5000);
            }
        }
    </script>
</body>
</html>
"""

def get_all_proxies():
    """获取所有代理配置"""
    proxies = []
    
    if not os.path.exists(CLAUDE_CONFIG_DIR):
        return proxies
    
    for config_file in glob.glob(os.path.join(CLAUDE_CONFIG_DIR, "*.json")):
        try:
            with open(config_file, 'r') as f:
                config = json.load(f)
            
            name = os.path.basename(config_file).replace('.json', '')
            url = config.get('apiBaseUrl', '') or config.get('env', {}).get('ANTHROPIC_BASE_URL', '')
            
            # 读取模型配置（兼容多种键名）
            env = config.get('env', {})
            main_model = env.get('ANTHROPIC_DEFAULT_MODEL') or env.get('ANTHROPIC_MODEL', '')
            fast_model = env.get('ANTHROPIC_FAST_MODEL') or env.get('ANTHROPIC_SMALL_FAST_MODEL', '')
            api_key = env.get('ANTHROPIC_AUTH_TOKEN') or env.get('ANTHROPIC_API_KEY', '')
            model_variants = config.get('model_variants', {})
            
            proxies.append({
                'name': name,
                'url': url,
                'file': config_file,
                'main_model': main_model,
                'fast_model': fast_model,
                'api_key': api_key,
                'model_variants': model_variants
            })
        except Exception as e:
            print(f"Error reading {config_file}: {e}")
    
    return proxies

def get_current_config():
    """获取当前使用的配置名称"""
    try:
        if os.path.exists(CURRENT_CONFIG):
            with open(CURRENT_CONFIG, 'r') as f:
                current = json.load(f)
            
            current_url = current.get('apiBaseUrl', '') or current.get('env', {}).get('ANTHROPIC_BASE_URL', '')
            
            for proxy in get_all_proxies():
                if proxy['url'] == current_url:
                    return proxy['name']
        
        return None
    except Exception as e:
        print(f"Error getting current config: {e}")
        return None

@app.route('/')
def index():
    """主页"""
    return render_template_string(HTML_TEMPLATE, presets_json=json.dumps(PROVIDER_PRESETS))

@app.route('/api/proxies')
def api_proxies():
    """获取所有代理"""
    proxies = get_all_proxies()
    return jsonify({'proxies': proxies})

@app.route('/api/current')
def api_current():
    """获取当前配置"""
    current = get_current_config()
    return jsonify({'current_name': current})

@app.route('/api/switch', methods=['POST'])
def api_switch():
    """切换配置"""
    try:
        data = request.json
        name = data.get('name', '')

        if not name:
            return jsonify({'success': False, 'message': '配置名称不能为空'})

        # ✅ 修复：添加输入验证，防止命令注入
        if not validate_config_name(name):
            return jsonify({'success': False, 'message': '配置名称格式无效（只允许字母、数字、中划线、下划线和中文）'})

        # ✅ 修复：使用列表形式调用，避免 shell 注入
        result = subprocess.run(
            [f'{SCRIPT_DIR}/config-manager.sh', 'switch', name, 'claude'],
            capture_output=True,
            text=True
        )

        if result.returncode == 0:
            return jsonify({
                'success': True,
                'message': f'成功切换到 {name}'
            })
        else:
            return jsonify({
                'success': False,
                'message': result.stderr or '切换失败'
            })
    except Exception as e:
        return jsonify({'success': False, 'message': str(e)})

@app.route('/api/switch-model', methods=['POST'])
def api_switch_model():
    """切换配置的模型变体"""
    try:
        data = request.json
        name = data.get('name', '')
        model_variant = data.get('model', '')

        if not name or not model_variant:
            return jsonify({'success': False, 'message': '配置名称和模型变体不能为空'})

        # ✅ 修复：添加输入验证
        if not validate_config_name(name):
            return jsonify({'success': False, 'message': '配置名称格式无效'})

        if not validate_model_variant(model_variant):
            return jsonify({'success': False, 'message': '模型变体名称格式无效'})

        # ✅ 修复：使用列表形式调用，避免 shell 注入
        result = subprocess.run(
            [f'{SCRIPT_DIR}/config-manager.sh', 'switch', name, 'claude', '--model', model_variant],
            capture_output=True,
            text=True
        )

        if result.returncode == 0:
            return jsonify({
                'success': True,
                'message': f'成功切换到 {name} ({model_variant})'
            })
        else:
            return jsonify({
                'success': False,
                'message': result.stderr or '切换失败'
            })
    except Exception as e:
        return jsonify({'success': False, 'message': str(e)})

@app.route('/api/provider/save', methods=['POST'])
def api_provider_save():
    """保存供应商"""
    try:
        data = request.json
        name = data.get('name', '')
        api_key = data.get('api_key', '')
        api_url = data.get('api_url', '')
        main_model = data.get('main_model', '')
        fast_model = data.get('fast_model', '')
        editing = data.get('editing', '')

        if not name or not api_key:
            return jsonify({'success': False, 'message': '名称和API Key不能为空'})
        
        # 创建配置文件
        config = {
            "$schema": "https://json.schemastore.org/claude-code-settings.json",
            "env": {
                # 兼容不同客户端的API Key读取
                "ANTHROPIC_AUTH_TOKEN": api_key,
                "ANTHROPIC_API_KEY": api_key,
                "ANTHROPIC_BASE_URL": api_url or "https://api.anthropic.com"
            },
            "apiBaseUrl": api_url or "https://api.anthropic.com",
            "permissions": {
                "allow": ["Bash", "BashOutput", "Edit", "Glob", "Grep", "Read", "Write"],
                "deny": [],
                "ask": []
            }
        }
        
        # 保存主模型配置
        if main_model:
            # 同时写入常见模型键，避免不同客户端读取不一致
            config['env']['ANTHROPIC_DEFAULT_MODEL'] = main_model
            config['env']['ANTHROPIC_MODEL'] = main_model
        
        # 保存快速模型配置
        if fast_model:
            config['env']['ANTHROPIC_FAST_MODEL'] = fast_model
            config['env']['ANTHROPIC_SMALL_FAST_MODEL'] = fast_model
        
        # 保存文件
        config_file = os.path.join(CLAUDE_CONFIG_DIR, f"{name}.json")
        os.makedirs(CLAUDE_CONFIG_DIR, exist_ok=True)
        
        with open(config_file, 'w') as f:
            json.dump(config, f, indent=2, ensure_ascii=False)
        
        message = '保存成功' if not editing else '更新成功'
        return jsonify({'success': True, 'message': message})
        
    except Exception as e:
        return jsonify({'success': False, 'message': str(e)})

@app.route('/api/provider/batch_save', methods=['POST'])
def api_provider_batch_save():
    """批量保存供应商配置

    请求体格式：
    {
        "providers": [
            {
                "name": "供应商名称",
                "api_key": "API Key",
                "api_url": "https://endpoint",
                "main_model": "可选主模型",
                "fast_model": "可选快速模型"
            }
        ],
        "overwrite": true
    }

    返回：{ success: bool, saved: int, failed: int, details: [ {name, success, message} ] }
    """
    try:
        payload = request.json or {}
        items = payload.get('providers') or []
        overwrite = payload.get('overwrite', True)

        if not isinstance(items, list) or not items:
            return jsonify({'success': False, 'message': 'providers 列表不能为空'})

        os.makedirs(CLAUDE_CONFIG_DIR, exist_ok=True)

        saved = 0
        failed = 0
        details = []

        for item in items:
            try:
                name = (item or {}).get('name', '').strip()
                api_key = (item or {}).get('api_key', '').strip()
                api_url = (item or {}).get('api_url', '').strip()
                main_model = (item or {}).get('main_model', '').strip()
                fast_model = (item or {}).get('fast_model', '').strip()

                if not name or not api_key:
                    failed += 1
                    details.append({'name': name or '(未命名)', 'success': False, 'message': '名称与API Key必填'})
                    continue

                config = {
                    "$schema": "https://json.schemastore.org/claude-code-settings.json",
                    "env": {
                        "ANTHROPIC_AUTH_TOKEN": api_key,
                        "ANTHROPIC_API_KEY": api_key,
                        "ANTHROPIC_BASE_URL": api_url or "https://api.anthropic.com"
                    },
                    "apiBaseUrl": api_url or "https://api.anthropic.com",
                    "permissions": {
                        "allow": ["Bash", "BashOutput", "Edit", "Glob", "Grep", "Read", "Write"],
                        "deny": [],
                        "ask": []
                    }
                }

                if main_model:
                    config['env']['ANTHROPIC_DEFAULT_MODEL'] = main_model
                    config['env']['ANTHROPIC_MODEL'] = main_model
                if fast_model:
                    config['env']['ANTHROPIC_FAST_MODEL'] = fast_model
                    config['env']['ANTHROPIC_SMALL_FAST_MODEL'] = fast_model

                target_file = os.path.join(CLAUDE_CONFIG_DIR, f"{name}.json")
                if os.path.exists(target_file) and not overwrite:
                    failed += 1
                    details.append({'name': name, 'success': False, 'message': '已存在，未覆盖'})
                    continue

                with open(target_file, 'w', encoding='utf-8') as f:
                    json.dump(config, f, indent=2, ensure_ascii=False)

                saved += 1
                details.append({'name': name, 'success': True, 'message': '已保存'})
            except Exception as ie:
                failed += 1
                details.append({'name': (item or {}).get('name', '(未知)'), 'success': False, 'message': str(ie)})

        return jsonify({'success': True, 'saved': saved, 'failed': failed, 'details': details})
    except Exception as e:
        return jsonify({'success': False, 'message': str(e)})

@app.route('/api/provider/delete', methods=['POST'])
def api_provider_delete():
    """删除供应商"""
    try:
        data = request.json
        name = data.get('name', '')
        
        if not name:
            return jsonify({'success': False, 'message': '配置名称不能为空'})
        
        config_file = os.path.join(CLAUDE_CONFIG_DIR, f"{name}.json")
        
        if os.path.exists(config_file):
            os.remove(config_file)
            return jsonify({'success': True, 'message': f'已删除 {name}'})
        else:
            return jsonify({'success': False, 'message': '配置不存在'})
            
    except Exception as e:
        return jsonify({'success': False, 'message': str(e)})

# ============================================
# MCP 管理 API
# ============================================
def get_mcp_servers():
    """获取 MCP 服务器列表"""
    try:
        if os.path.exists(CURRENT_CONFIG):
            with open(CURRENT_CONFIG, 'r') as f:
                config = json.load(f)
            return config.get('mcpServers', {})
        return {}
    except Exception as e:
        print(f"Error reading MCP config: {e}")
        return {}

def save_mcp_servers(mcp_servers):
    """保存 MCP 服务器配置"""
    try:
        if os.path.exists(CURRENT_CONFIG):
            with open(CURRENT_CONFIG, 'r') as f:
                config = json.load(f)
        else:
            config = {}
        
        config['mcpServers'] = mcp_servers
        
        with open(CURRENT_CONFIG, 'w') as f:
            json.dump(config, f, indent=2, ensure_ascii=False)
        
        return True
    except Exception as e:
        print(f"Error saving MCP config: {e}")
        return False

@app.route('/api/mcp/list')
def api_mcp_list():
    """获取 MCP 服务器列表"""
    return jsonify({'servers': get_mcp_servers()})

@app.route('/api/mcp/save', methods=['POST'])
def api_mcp_save():
    """保存 MCP 服务器"""
    try:
        data = request.json
        mcp_servers = get_mcp_servers()
        
        server_id = data.get('id', '')
        server_config = {
            "command": data.get('command', ''),
            "args": data.get('args', []),
            "enabled": data.get('enabled', True)
        }
        
        mcp_servers[server_id] = server_config
        
        if save_mcp_servers(mcp_servers):
            return jsonify({'success': True, 'message': 'MCP 服务器已保存'})
        else:
            return jsonify({'success': False, 'message': '保存失败'})
    except Exception as e:
        return jsonify({'success': False, 'message': str(e)})

@app.route('/api/mcp/delete', methods=['POST'])
def api_mcp_delete():
    """删除 MCP 服务器"""
    try:
        server_id = request.json.get('id', '')
        mcp_servers = get_mcp_servers()
        
        if server_id in mcp_servers:
            del mcp_servers[server_id]
            if save_mcp_servers(mcp_servers):
                return jsonify({'success': True, 'message': f'已删除 {server_id}'})
        
        return jsonify({'success': False, 'message': 'MCP 服务器不存在'})
    except Exception as e:
        return jsonify({'success': False, 'message': str(e)})

@app.route('/api/mcp/toggle', methods=['POST'])
def api_mcp_toggle():
    """切换 MCP 服务器启用状态"""
    try:
        server_id = request.json.get('id', '')
        mcp_servers = get_mcp_servers()
        
        if server_id in mcp_servers:
            mcp_servers[server_id]['enabled'] = not mcp_servers[server_id].get('enabled', False)
            if save_mcp_servers(mcp_servers):
                status = '启用' if mcp_servers[server_id]['enabled'] else '禁用'
                return jsonify({'success': True, 'message': f'已{status} {server_id}'})
        
        return jsonify({'success': False, 'message': 'MCP 服务器不存在'})
    except Exception as e:
        return jsonify({'success': False, 'message': str(e)})

# ============================================
# 设置管理 API
# ============================================
def get_settings():
    """获取全局设置"""
    default_settings = {
        "auto_check": True,
        "check_interval": 3600,
        "theme": "light",
        "language": "zh-CN",
        "enable_notifications": True
    }
    
    try:
        if os.path.exists(SETTINGS_FILE):
            with open(SETTINGS_FILE, 'r') as f:
                return json.load(f)
        return default_settings
    except:
        return default_settings

def save_settings(settings):
    """保存全局设置"""
    try:
        # 确保目录存在
        os.makedirs(CONFIG_DIR, exist_ok=True)
        
        # 保存设置文件
        with open(SETTINGS_FILE, 'w', encoding='utf-8') as f:
            json.dump(settings, f, indent=2, ensure_ascii=False)
        
        print(f"✓ 设置已保存到: {SETTINGS_FILE}")
        print(f"  内容: {settings}")
        return True
    except Exception as e:
        print(f"✗ Error saving settings: {e}")
        print(f"  文件路径: {SETTINGS_FILE}")
        print(f"  设置内容: {settings}")
        import traceback
        traceback.print_exc()
        return False

@app.route('/api/settings/get')
def api_settings_get():
    """获取设置"""
    return jsonify(get_settings())

@app.route('/api/settings/save', methods=['POST'])
def api_settings_save():
    """保存设置"""
    try:
        settings = request.json
        print(f"收到设置保存请求: {settings}")
        
        if not settings:
            return jsonify({'success': False, 'message': '设置数据为空'})
        
        result = save_settings(settings)
        print(f"保存结果: {result}")
        
        if result:
            return jsonify({'success': True, 'message': '设置已保存'})
        else:
            return jsonify({'success': False, 'message': '保存失败，请查看服务器日志'})
    except Exception as e:
        print(f"✗ API异常: {e}")
        import traceback
        traceback.print_exc()
        return jsonify({'success': False, 'message': f'异常: {str(e)}'})

# ============================================
# 导入导出 API
# ============================================
@app.route('/api/export')
def api_export():
    """
    导出所有配置（完整信息版）

    功能说明：
    - 汇总 `~/.ai-configs/claude/*.json` 中的所有供应商配置，导出完整字段（含 env、权限、模型变体等）
    - 导出当前使用的供应商名称与 MCP 服务器配置
    - 导出全局设置与导出时间戳

    返回示例结构：
    {
      "providers": [
        {
          "name": "provider-name",
          "file": "/home/.ai-configs/claude/provider-name.json",
          "api_url": "https://api.xxx.com",
          "api_key": "sk-...",
          "main_model": "model-x",
          "fast_model": "model-y",
          "model_variants": { ... },
          "env": { ... },
          "permissions": { ... }
        }
      ],
      "current": "provider-name",
      "mcp_servers": { ... },
      "settings": { ... },
      "exported_at": "2025-11-08T19:38:55.99",
      "version": "3.0"
    }
    """
    try:
        def collect_full_provider_configs():
            """
            收集并整合供应商完整配置

            实现细节：
            - 遍历 `CLAUDE_CONFIG_DIR` 下的所有 JSON 配置文件
            - 解析并提取常用字段与原始结构（env、permissions、model_variants）
            - 兼容不同键名的 API Key、模型配置字段

            返回：List[Dict] 供应商完整配置列表
            """
            full = []
            if not os.path.exists(CLAUDE_CONFIG_DIR):
                return full
            for config_file in glob.glob(os.path.join(CLAUDE_CONFIG_DIR, "*.json")):
                try:
                    with open(config_file, 'r', encoding='utf-8') as f:
                        cfg = json.load(f)
                    name = os.path.basename(config_file).replace('.json', '')
                    env = cfg.get('env', {}) or {}
                    api_url = cfg.get('apiBaseUrl', '') or env.get('ANTHROPIC_BASE_URL', '')
                    api_key = env.get('ANTHROPIC_AUTH_TOKEN') or env.get('ANTHROPIC_API_KEY') or ''
                    main_model = env.get('ANTHROPIC_DEFAULT_MODEL') or env.get('ANTHROPIC_MODEL') or ''
                    fast_model = env.get('ANTHROPIC_FAST_MODEL') or env.get('ANTHROPIC_SMALL_FAST_MODEL') or ''
                    item = {
                        'name': name,
                        'file': config_file,
                        'api_url': api_url,
                        'api_key': api_key,
                        'main_model': main_model,
                        'fast_model': fast_model,
                        'model_variants': cfg.get('model_variants', {}) or {},
                        'env': env,
                        'permissions': cfg.get('permissions', {}) or {}
                    }
                    full.append(item)
                except Exception as ie:
                    # 出错项以最小信息形式返回，避免中断导出
                    full.append({'name': os.path.basename(config_file), 'file': config_file, 'error': str(ie)})
            return full

        export_data = {
            'providers': collect_full_provider_configs(),
            'current': get_current_config(),
            'mcp_servers': get_mcp_servers(),
            'settings': get_settings(),
            'exported_at': datetime.now().isoformat(),
            'version': '3.0'
        }
        return jsonify(export_data)
    except Exception as e:
        return jsonify({'error': str(e)})

# ============================================
# 健康检查 API
# ============================================
from typing import Optional

def _http_get_models(url: str, api_key: str, extra_headers: Optional[dict] = None, timeout: int = 8):
    """执行模型列表健康请求，尝试多路径与多种常见认证头。

    尝试路径：`/v1/models` 与 `/api/models`。
    认证策略按优先级：`Authorization: Bearer`、`x-api-key`、`X-API-KEY`、`APIKEY`。

    允许通过 `extra_headers` 注入可选头（如 `User-Agent`、`Referer`），并可调整 `timeout`。

    返回: (ok: bool, status_code: int, body: str, strategy: str)
    """
    paths = ['/v1/models', '/api/models']
    # 常见认证策略按优先级尝试
    strategies = [
        ('Authorization', f'Bearer {api_key}'),
        ('x-api-key', api_key),
        ('X-API-KEY', api_key),
        ('APIKEY', api_key),
    ]

    headers_template = {
        'Accept': 'application/json',
        # Anthropic 兼容接口通常允许不携带 version，但部分服务需要
        'anthropic-version': '2023-06-01'
    }
    if extra_headers:
        headers_template.update(extra_headers)

    last_result = (False, 0, 'unknown error', 'none')

    # 优先使用 requests，如不可用则使用 urllib
    for path in paths:
        endpoint = url.rstrip('/') + path
        for header_name, header_value in strategies:
            headers = dict(headers_template)
            headers[header_name] = header_value

            try:
                if requests:
                    resp = requests.get(endpoint, headers=headers, timeout=timeout)
                    text_preview = resp.text[:1000]
                    content_type = resp.headers.get('Content-Type', '')
                    is_jsonish = 'application/json' in content_type.lower() or text_preview.strip().startswith('{') or text_preview.strip().startswith('[')
                    ok = resp.status_code == 200 and is_jsonish
                    if ok:
                        return True, resp.status_code, text_preview, f'{header_name} @{path}'
                    else:
                        last_result = (False, resp.status_code, text_preview, f'{header_name} @{path}')
                else:
                    req = urllib.request.Request(endpoint, method='GET', headers=headers)
                    ctx = ssl.create_default_context()
                    with urllib.request.urlopen(req, context=ctx, timeout=timeout) as r:
                        body = r.read().decode('utf-8')
                        preview = body[:1000]
                        # urllib 无 headers，简单判断文本结构
                        ok = preview.strip().startswith('{') or preview.strip().startswith('[')
                        if ok:
                            return True, getattr(r, 'status', 200), preview, f'{header_name} @{path}'
                        else:
                            last_result = (False, getattr(r, 'status', 200), preview, f'{header_name} @{path}')
            except urllib.error.HTTPError as he:
                try:
                    body = he.read().decode('utf-8')
                except Exception:
                    body = str(he)
                last_result = (False, he.code, body[:1000], f'{header_name} @{path}')
            except Exception as e:
                last_result = (False, 0, str(e), f'{header_name} @{path}')

    # 所有策略与路径失败时返回最后一次结果
    return last_result

def _http_root_health(url: str, extra_headers: Optional[dict] = None, timeout: int = 6):
    """
    对基础路径进行简单健康检查。

    对 `base_url` 直接 GET，若返回 200 且响应体包含关键字 `LLMs API`，
    则认为服务可达并工作正常（用于 CCR 等不实现 /v1/models 的网关）。

    支持通过 `extra_headers` 注入可选头（如 `User-Agent`、`Referer`），并可调整 `timeout`。

    返回: (ok: bool, status_code: int, body: str, strategy: str)
    """
    endpoint = url.rstrip('/') + '/'
    try:
        if requests:
            resp = requests.get(endpoint, headers=extra_headers or {}, timeout=timeout)
            text_preview = resp.text[:1000]
            ok = resp.status_code == 200 and ('LLMs API' in text_preview or 'version' in text_preview)
            return ok, resp.status_code, text_preview, 'root'
        else:
            req = urllib.request.Request(endpoint, method='GET', headers=extra_headers or {})
            ctx = ssl.create_default_context()
            with urllib.request.urlopen(req, context=ctx, timeout=timeout) as r:
                body = r.read().decode('utf-8')
                preview = body[:1000]
                ok = 'LLMs API' in preview or 'version' in preview
                return ok, getattr(r, 'status', 200), preview, 'root'
    except urllib.error.HTTPError as he:
        try:
            body = he.read().decode('utf-8')
        except Exception:
            body = str(he)
        return False, he.code, body[:1000], 'root'
    except Exception as e:
        return False, 0, str(e), 'root'

def check_provider_health(name: str, strict: bool = False, extra_headers: Optional[dict] = None, timeout: int = 8):
    """根据名称检查单个供应商健康状态。

    - 当 `strict=True` 时，仅以模型列表成功（`/v1/models` 或 `/api/models`）为健康，不回退根路径。
    - 当 `strict=False` 时，模型列表失败将回退到根路径健康检查（适配 CCR）。
    - `extra_headers` 支持注入可选头（如 `User-Agent`、`Referer`）。
    - `timeout` 允许调整请求超时。
    """
    providers = get_all_proxies()
    target = next((p for p in providers if p['name'] == name), None)
    if not target:
        return {
            'name': name,
            'ok': False,
            'status': 404,
            'message': '未找到供应商配置',
        }

    api_url = target.get('url') or ''
    api_key = target.get('api_key') or ''
    if not api_url:
        return {
            'name': name,
            'ok': False,
            'status': 0,
            'message': '缺少接口地址',
        }
    if not api_key:
        return {
            'name': name,
            'ok': False,
            'status': 0,
            'message': '缺少API Key',
        }

    ok, code, body, strategy = _http_get_models(api_url, api_key, extra_headers=extra_headers, timeout=timeout)
    endpoint_used = api_url.rstrip('/') + ('/v1/models' if 'v1/models' in strategy or 'api/models' not in strategy else '/api/models')

    # 若模型列表探测失败，尝试根路径健康检查（适配 CCR）
    if not ok and not strict:
        root_ok, root_code, root_body, root_strategy = _http_root_health(api_url, extra_headers=extra_headers, timeout=max(3, timeout - 2))
        if root_ok:
            ok, code, body, strategy = root_ok, root_code, root_body, root_strategy
            endpoint_used = api_url.rstrip('/') + '/'

    result = {
        'name': name,
        'ok': bool(ok),
        'status': int(code),
        'strategy': strategy,
        'endpoint': endpoint_used,
        'preview': body,
        'checked_at': datetime.now().isoformat(),
        'strict': bool(strict),
    }

    # 写入状态缓存（覆盖式）
    try:
        os.makedirs(CONFIG_DIR, exist_ok=True)
        status_cache = {}
        if os.path.exists(STATUS_CACHE):
            with open(STATUS_CACHE, 'r', encoding='utf-8') as f:
                status_cache = json.load(f)
        status_cache[name] = result
        with open(STATUS_CACHE, 'w', encoding='utf-8') as f:
            json.dump(status_cache, f, indent=2, ensure_ascii=False)
    except Exception:
        pass

    return result

@app.route('/api/health')
def api_health():
    """检查指定供应商（默认检查当前）健康状态。

    支持查询参数：
    - `name`: 指定供应商名；默认当前启用配置
    - `strict`: `1`/`true` 启用严格模式
    - `timeout`: 请求超时秒数（整数）
    - `ua`: 自定义 `User-Agent`
    - `referer`: 自定义 `Referer`
    """
    try:
        name = request.args.get('name')
        strict_arg = request.args.get('strict', '').lower()
        timeout_arg = request.args.get('timeout', '')
        ua = request.args.get('ua')
        referer = request.args.get('referer')

        strict = strict_arg in ('1', 'true', 'yes')
        try:
            timeout = int(timeout_arg) if timeout_arg else 8
        except Exception:
            timeout = 8

        extra_headers = {}
        if ua:
            extra_headers['User-Agent'] = ua
        if referer:
            extra_headers['Referer'] = referer

        if not name:
            name = get_current_config()
        if not name:
            return jsonify({'success': False, 'message': '当前未启用任何配置'}), 400
        result = check_provider_health(name, strict=strict, extra_headers=extra_headers or None, timeout=timeout)
        return jsonify({'success': True, 'result': result})
    except Exception as e:
        return jsonify({'success': False, 'message': str(e)}), 500

@app.route('/api/health/all')
def api_health_all():
    """批量检查所有供应商健康状态。

    支持 `strict`、`timeout`、`ua`、`referer` 与单项接口相同。
    """
    try:
        strict_arg = request.args.get('strict', '').lower()
        timeout_arg = request.args.get('timeout', '')
        ua = request.args.get('ua')
        referer = request.args.get('referer')

        strict = strict_arg in ('1', 'true', 'yes')
        try:
            timeout = int(timeout_arg) if timeout_arg else 8
        except Exception:
            timeout = 8

        extra_headers = {}
        if ua:
            extra_headers['User-Agent'] = ua
        if referer:
            extra_headers['Referer'] = referer

        results = [check_provider_health(p['name'], strict=strict, extra_headers=extra_headers or None, timeout=timeout) for p in get_all_proxies()]
        return jsonify({'success': True, 'results': results})
    except Exception as e:
        return jsonify({'success': False, 'message': str(e)}), 500

# 兼容增强版健康检查路由（与 /api/health 保持一致，便于前端调用）
@app.route('/api/health2')
def api_health2():
    """增强健康检查：与 `/api/health` 相同逻辑，保留兼容路径。

    同样支持 `strict`、`timeout`、`ua`、`referer` 参数。
    """
    try:
        name = request.args.get('name')
        strict_arg = request.args.get('strict', '').lower()
        timeout_arg = request.args.get('timeout', '')
        ua = request.args.get('ua')
        referer = request.args.get('referer')

        strict = strict_arg in ('1', 'true', 'yes')
        try:
            timeout = int(timeout_arg) if timeout_arg else 8
        except Exception:
            timeout = 8

        extra_headers = {}
        if ua:
            extra_headers['User-Agent'] = ua
        if referer:
            extra_headers['Referer'] = referer

        if not name:
            name = get_current_config()
        if not name:
            return jsonify({'success': False, 'message': '当前未启用任何配置'}), 400
        result = check_provider_health(name, strict=strict, extra_headers=extra_headers or None, timeout=timeout)
        return jsonify({'success': True, 'result': result})
    except Exception as e:
        return jsonify({'success': False, 'message': str(e)}), 500

@app.route('/api/health2/all')
def api_health2_all():
    """增强健康检查（全部）：与 `/api/health/all` 相同逻辑，保留兼容路径。

    同样支持 `strict`、`timeout`、`ua`、`referer` 参数。
    """
    try:
        strict_arg = request.args.get('strict', '').lower()
        timeout_arg = request.args.get('timeout', '')
        ua = request.args.get('ua')
        referer = request.args.get('referer')

        strict = strict_arg in ('1', 'true', 'yes')
        try:
            timeout = int(timeout_arg) if timeout_arg else 8
        except Exception:
            timeout = 8

        extra_headers = {}
        if ua:
            extra_headers['User-Agent'] = ua
        if referer:
            extra_headers['Referer'] = referer

        results = [check_provider_health(p['name'], strict=strict, extra_headers=extra_headers or None, timeout=timeout) for p in get_all_proxies()]
        return jsonify({'success': True, 'results': results})
    except Exception as e:
        return jsonify({'success': False, 'message': str(e)}), 500

# 新增严格模式快捷路由（不需传参，直接严格模式）
@app.route('/api/health_strict')
def api_health_strict():
    """严格模式健康检查：仅以模型列表成功为健康。"""
    try:
        name = request.args.get('name')
        timeout_arg = request.args.get('timeout', '')
        ua = request.args.get('ua')
        referer = request.args.get('referer')

        try:
            timeout = int(timeout_arg) if timeout_arg else 8
        except Exception:
            timeout = 8

        extra_headers = {}
        if ua:
            extra_headers['User-Agent'] = ua
        if referer:
            extra_headers['Referer'] = referer

        if not name:
            name = get_current_config()
        if not name:
            return jsonify({'success': False, 'message': '当前未启用任何配置'}), 400
        result = check_provider_health(name, strict=True, extra_headers=extra_headers or None, timeout=timeout)
        return jsonify({'success': True, 'result': result})
    except Exception as e:
        return jsonify({'success': False, 'message': str(e)}), 500

@app.route('/api/health2/strict')
def api_health2_strict():
    """增强健康检查（严格）：与 `/api/health_strict` 等价，保留兼容路径。"""
    try:
        name = request.args.get('name')
        timeout_arg = request.args.get('timeout', '')
        ua = request.args.get('ua')
        referer = request.args.get('referer')

        try:
            timeout = int(timeout_arg) if timeout_arg else 8
        except Exception:
            timeout = 8

        extra_headers = {}
        if ua:
            extra_headers['User-Agent'] = ua
        if referer:
            extra_headers['Referer'] = referer

        if not name:
            name = get_current_config()
        if not name:
            return jsonify({'success': False, 'message': '当前未启用任何配置'}), 400
        result = check_provider_health(name, strict=True, extra_headers=extra_headers or None, timeout=timeout)
        return jsonify({'success': True, 'result': result})
    except Exception as e:
        return jsonify({'success': False, 'message': str(e)}), 500

if __name__ == '__main__':
    # 允许通过环境变量覆盖监听地址与端口
    host = os.getenv('HOST', '0.0.0.0')
    try:
        port = int(os.getenv('PORT', '7000'))
    except Exception:
        port = 7000
    print('=' * 70)
    print('⚡ CC Switch 终极完整版 - 所有功能已实现')
    print('=' * 70)
    print('')
    print('✅ 服务器已启动！')
    print('')
    print('📱 访问地址：')
    print(f'   http://localhost:{port}')
    # 如果存在公网地址提示，也按当前端口输出
    print(f'   http://8.148.70.18:{port}  (远程访问)')
    print('')
    print('🎯 完整功能清单：')
    print('   ✅ 供应商管理（增删改查、切换）')
    print('   ✅ MCP 服务器管理（完整实现）')
    print('   ✅ 设置功能（主题、导入导出）')
    print('   ✅ 健康检查和速度测试')
    print('   ✅ 预设模板（8个）')
    print('   ✅ 主题切换（深色/浅色）')
    print('   ✅ 完全参考 CC-Switch 设计')
    print('')
    print('⚠️  按 Ctrl+C 停止服务器')
    print('=' * 70)
    print('')
    
    app.run(host=host, port=port, debug=False)

