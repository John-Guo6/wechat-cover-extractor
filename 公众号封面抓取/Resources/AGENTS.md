# Agents 指南 — 公众号封面抓取工具

## 代理规则

1. 禁止自动删除文件，删除需要先申请
2. 每次上下文压缩时触发 memory-recorder + error-recorder

## 错误记录

| # | 日期 | 错误表象 | 根因 | 修复方式 |
|---|------|---------|------|---------|
| 1 | 2026-06-24 | Windows 下 `UnicodeDecodeError: 'cp950' codec can't decode byte 0xbf` + `AttributeError: 'NoneType' object has no attribute 'strip'` | 使用 `subprocess` 调用 curl，Windows 中文环境下 stdout 编码为 cp950，curl 输出的二进制图片数据无法解码 | 改用 `requests` 库替代 subprocess+curl，彻底绕过编码问题 |
| 2 | 2026-06-29 | 用户执行 `./run.sh <https://...>` 报 bash syntax error | 用户把尖括号 `<url>` 当成命令的一部分输入了 | 告知用户去掉尖括号，直接传 URL：`./run.sh https://...` |
| 3 | 2026-06-29 | GitHub token `ghp_VjJS...` 暴露在对话中 | 对话文本中明文包含了 GitHub Personal Access Token | 需在 https://github.com/settings/tokens 吊销该 token，替换为新 token |

## 重要提醒

- GitHub token 泄露：`ghp_REPLACED_TOKEN` 已出现在对话历史中，**必须立即吊销**。
