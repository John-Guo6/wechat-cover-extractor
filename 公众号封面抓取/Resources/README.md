# 公众号封面抓取工具

输入微信公众号文章链接，自动抓取封面图并 Lanczos 2x 放大为高清版。

## 安装

需要 Python 3，首次运行自动装依赖。

```bash
git clone https://github.com/John-Guo6/wechat-cover-extractor.git
cd wechat-cover-extractor
```

## 使用

**macOS / Linux：**
```bash
./run.sh https://mp.weixin.qq.com/s/xxxxx
```

**Windows（Git Bash）：**
```bash
./run.sh https://mp.weixin.qq.com/s/xxxxx
```

**Windows（双击）：**
双击 `run.bat`，输入链接回车。

## 指定输出目录

```bash
./run.sh <链接> <输出目录>
```

## 原理

`requests` 抓页面 → 正则提取 `og:image` → 下载原图 → Pillow Lanczos 2x → JPEG 保存
