# 公众号封面抓取工具 — 项目记忆

## 代理规则

1. 完成重要变更后自动更新本文档并推送
2. 会话结束/压缩前询问是否更新
3. 记录每次会话使用的 Skill/Mode

## 目标

输入微信公众号文章链接 → 自动抓取封面图 → Lanczos 2x 放大 → 保存高清版。

## 关键决策

- **语言**：Python 3，纯脚本，零外部运行时依赖
- **抓取方式**：`requests` 库（替代 curl，解决 Windows cp950 编码问题）
- **封面提取**：正则匹配 `og:image` → `msg_cdn_url` → `cdn_url_1_1`
- **图片放大**：Pillow `Image.LANCZOS` 2x，JPEG quality 95
- **输出目录**：默认 `抓取结果/`，支持命令行第二参数自定义
- **跨平台**：macOS / Linux / Windows 均可用
- **托管**：GitHub 公开仓库 `John-Guo6/wechat-cover-extractor`

## 当前数据

- 无持久化数据，每次运行独立抓取
- 输出文件命名：优先文章标题，否则时间戳

## 文件清单

| 文件 | 用途 |
|------|------|
| `wechat_cover.py` | 主程序 |
| `run.sh` | macOS/Linux 启动脚本 |
| `run.bat` | Windows 双击启动脚本 |
| `.gitignore` | 忽略 .DS_Store、抓取结果、缓存 |
| `README.md` | 使用说明 |
| `memory.md` | 项目记忆文档 |

## 在线地址

无（纯本地工具）

## GitHub

https://github.com/John-Guo6/wechat-cover-extractor

## 已完成的里程碑

- [x] 封面抓取 + Lanczos 2x 放大
- [x] 支持自定义输出目录
- [x] 跨平台兼容（requests 替代 curl）
- [x] 自动安装依赖
- [x] run.sh / run.bat 一键启动
- [x] GitHub 仓库创建 + README
- [x] memory.md 创建

## 待办

- [ ] 支持批量链接抓取
- [ ] 添加日志功能

## 会话记录

| 日期 | 模式/Skill | 变更摘要 |
|------|-----------|---------|
| 2026-06-23 | wechat-cover-extractor | 创建 wechat_cover.py，实现抓取+Lanczos放大 |
| 2026-06-23 | using-superpowers | 添加 run.sh 快捷脚本 |
| 2026-06-23 | wechat-cover-extractor | 添加自定义输出目录参数 |
| 2026-06-24 | wechat-cover-extractor | 切换 requests+windows 兼容，添加 run.bat |
| 2026-06-28 | memory-recorder | 初始化 Git 仓库，上传 GitHub，创建 README + memory.md |
| 2026-06-29 | memory-recorder, error-recorder | 上下文压缩触发；创建 AGENTS.md 记录3个错误（cp950编码/token泄露/bash语法）；补充代理规则 |
