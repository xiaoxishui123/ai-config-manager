// ==UserScript==
// @name         CCR Auto Token Injector
// @namespace    http://172.16.81.220:3456/
// @version      1.0.0
// @description  自动从 /api/config 发现 APIKEY 并注入到 localStorage，避免首次加载 401。
// @match        http://172.16.81.220:3456/ui/*
// @match        http://172.16.81.220:3456/*
// @grant        none
// @run-at       document-start
//
// 使用说明：
// 1) 安装浏览器扩展 Tampermonkey（或兼容的用户脚本管理器）。
// 2) 将本脚本内容粘贴为新建脚本并启用。
// 3) 打开 CCR Web UI（例如 http://172.16.81.220:3456/ui/）。
// 4) 首次加载会自动注入令牌并刷新页面，之后受保护接口返回 200。

/* 函数级注释：
 * ensureOnce 标记：避免重复刷新导致的循环。通过 localStorage 键 "ccrAutoAuthDone" 控制一次性注入。
 */
(function() {
  'use strict';

  /**
   * 函数级注释：判断是否需要注入令牌。
   * - 当 localStorage 中不存在 'token' 或标记未设置时返回 true；
   * - 防止在已有令牌时重复注入与刷新。
   */
  function shouldInjectToken() {
    try {
      const hasToken = !!localStorage.getItem('token');
      const doneFlag = !!localStorage.getItem('ccrAutoAuthDone');
      return !hasToken && !doneFlag;
    } catch (e) {
      return true;
    }
  }

  /**
   * 函数级注释：从 /api/config 拉取配置，提取 APIKEY 并存入 localStorage。
   * 拉取成功后设置一次性标记并触发页面刷新，以便后续请求携带 Authorization。
   */
  async function fetchConfigAndInject() {
    try {
      const resp = await fetch('/api/config', { method: 'GET' });
      if (!resp.ok) return;
      const cfg = await resp.json();
      const key = cfg && (cfg.APIKEY || (cfg.apikey || cfg.ApiKey));
      if (typeof key === 'string' && key.length > 0) {
        localStorage.setItem('token', key);
        localStorage.setItem('ccrAutoAuthDone', '1');
        // 刷新以使 UI 重新发起受保护接口请求并获得 200。
        location.reload();
      }
    } catch (err) {
      // 静默失败：保持 UI 可用，不中断页面加载。
    }
  }

  /**
   * 函数级注释：初始化入口。
   * 在 document-start 阶段进行最早的注入尝试，降低 401 概率。
   */
  function init() {
    if (!shouldInjectToken()) return;
    // 尽量在早期阶段发起，避免 UI 初始化阶段的受保护接口 401。
    fetchConfigAndInject();
  }

  init();
})();