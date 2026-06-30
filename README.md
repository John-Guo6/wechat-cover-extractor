# 公众号封面抓取工具

输入微信公众号文章链接，自动抓取封面图并 Lanczos 2x 放大为高清版。

## 方式一：macOS 原生 App（推荐）

双击 `公众号封面抓取.app` → 粘贴链接 → 选保存位置 → 一键抓取。

或打开 `公众号封面抓取.xcodeproj` 在 Xcode 中 ⌘R 运行。

## 方式二：终端命令

需要 Python 3，首次运行自动装依赖。

```bash
# 安装
git clone https://github.com/John-Guo6/wechat-cover-extractor.git
cd wechat-cover-extractor

# 使用
./run.sh https://mp.weixin.qq.com/s/xxxxx

# 指定输出目录
./run.sh https://mp.weixin.qq.com/s/xxxxx ~/Desktop/我的封面
```

**Windows（Git Bash）：**
```bash
./run.sh https://mp.weixin.qq.com/s/xxxxx
```

**Windows（双击）：** 双击 `run.bat`，输入链接回车。

## 文件结构

```
├── 公众号封面抓取.app          ← macOS 原生应用（双击即用）
├── 公众号封面抓取.xcodeproj/    ← Xcode 工程（⌘R 运行/调试）
├── Sources/                    ← SwiftUI 源码（App / ContentView / ViewModel）
├── Resources/                  ← Python 脚本 + 文档
│   ├── wechat_cover.py         ← 核心抓取 + Lanczos 2x 放大
│   ├── run.sh / run.bat        ← 跨平台终端启动
│   └── README.md / AGENTS.md / memory.md
└── 抓取结果/                   ← 默认输出目录
```

## 原理

`requests` 抓页面 → 正则提取 `og:image` → 下载原图 → Pillow Lanczos 2x → JPEG 保存
