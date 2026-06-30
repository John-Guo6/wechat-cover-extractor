#!/usr/bin/env python3
"""
微信公众号封面抓取 + Lanczos 2x 放大工具

用法:
    python3 wechat_cover.py <公众号文章链接> [输出目录]

首次运行会自动安装 requests 和 Pillow。
"""

import os
import re
import subprocess
import sys
import tempfile
import time
from typing import Optional
from pathlib import Path


# ── 自动安装依赖 ─────────────────────────────────────
def _ensure_package(pkg_name: str, import_name: str = None):
    if import_name is None:
        import_name = pkg_name
    try:
        __import__(import_name)
    except ImportError:
        print(f"⏳ 正在安装 {pkg_name}...")
        subprocess.check_call(
            [sys.executable, "-m", "pip", "install", pkg_name, "-q"]
        )

_ensure_package("requests")
_ensure_package("Pillow", "PIL")

import requests
from PIL import Image


# ── 配置 ──────────────────────────────────────────────
DEFAULT_OUTPUT_DIR = Path(__file__).resolve().parent / "抓取结果"
OUTPUT_DIR = None

USER_AGENT = (
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) "
    "AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36"
)


# ── 步骤 1: 抓取页面 HTML ─────────────────────────────
def fetch_page(url: str) -> str:
    """用 requests 抓取文章页面 HTML。"""
    try:
        resp = requests.get(url, headers={"User-Agent": USER_AGENT}, timeout=15)
        resp.raise_for_status()
        resp.encoding = "utf-8"
        if not resp.text.strip():
            raise ValueError("返回内容为空")
        return resp.text
    except Exception as e:
        print(f"❌ 抓取页面失败: {e}", file=sys.stderr)
        sys.exit(1)


# ── 步骤 2: 提取封面图 URL ─────────────────────────────
def extract_cover_url(html: str) -> Optional[str]:
    """从微信公众号文章 HTML 中提取封面图 URL。"""
    m = re.search(r'<meta\s+property="og:image"\s+content="([^"]+)"', html)
    if m:
        return m.group(1).replace("&amp;", "&")

    m = re.search(r'var\s+msg_cdn_url\s*=\s*["\']([^"\']+)["\']', html)
    if m:
        return m.group(1)

    m = re.search(r'var\s+cdn_url_1_1\s*=\s*["\']([^"\']+)["\']', html)
    if m:
        return m.group(1)

    return None


# ── 步骤 2.5: 提取文章标题（用作文件名） ────────────────
def extract_title(html: str) -> Optional[str]:
    """尝试从 HTML 中提取文章标题。"""
    m = re.search(r'<meta\s+property="og:title"\s+content="([^"]+)"', html)
    if m:
        title = m.group(1).strip()
        title = re.sub(r'[\\/*?:"<>|]', "", title)
        return title[:60]
    return None


# ── 步骤 3: 下载原图 ──────────────────────────────────
def download_image(url: str, dest: str) -> bool:
    """用 requests 下载封面原图。"""
    try:
        resp = requests.get(url, timeout=15)
        resp.raise_for_status()
        with open(dest, "wb") as f:
            f.write(resp.content)
        return os.path.getsize(dest) > 0
    except Exception as e:
        print(f"❌ 下载图片失败: {e}", file=sys.stderr)
        return False


# ── 步骤 4: Lanczos 2x 放大 ────────────────────────────
def upscale(input_path: str, output_path: str) -> tuple:
    """用 Pillow Lanczos 算法 2x 放大图片，保存为 JPEG。"""
    img = Image.open(input_path)
    w, h = img.size
    new_size = (w * 2, h * 2)
    upscaled = img.resize(new_size, Image.LANCZOS)
    upscaled.save(output_path, "JPEG", quality=95)
    return new_size


# ── 主流程 ────────────────────────────────────────────
def main():
    if len(sys.argv) < 2:
        print("用法: python3 wechat_cover.py <公众号文章链接> [输出目录]", file=sys.stderr)
        sys.exit(1)

    global OUTPUT_DIR
    if len(sys.argv) >= 3:
        OUTPUT_DIR = Path(sys.argv[2]).resolve()
    else:
        OUTPUT_DIR = DEFAULT_OUTPUT_DIR
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

    article_url = sys.argv[1].strip()

    # 1) 抓取页面
    print(f"🌐 抓取页面: {article_url[:80]}...")
    html = fetch_page(article_url)

    # 2) 提取封面 URL
    cover_url = extract_cover_url(html)
    if not cover_url:
        print("❌ 未能从页面中提取到封面图 URL", file=sys.stderr)
        sys.exit(1)
    print(f"📸 封面 URL: {cover_url[:100]}...")

    # 2.5) 尝试提取标题作为文件名
    title = extract_title(html)
    if title:
        filename_base = re.sub(r'\s+', '_', title)
    else:
        filename_base = f"cover_{int(time.time())}"
    output_path = OUTPUT_DIR / f"{filename_base}.jpg"

    # 3) 下载 + 4) 放大
    with tempfile.NamedTemporaryFile(suffix=".jpg", delete=False) as tmp:
        tmp_path = tmp.name

    try:
        print("⬇️  下载封面原图...")
        if not download_image(cover_url, tmp_path):
            print("❌ 下载封面图失败", file=sys.stderr)
            sys.exit(1)

        print("🔍 Lanczos 2x 放大中...")
        new_size = upscale(tmp_path, str(output_path))

        size_kb = os.path.getsize(output_path) / 1024
        print(f"\n✅ 完成！")
        print(f"   路径: {output_path}")
        print(f"   尺寸: {new_size[0]}×{new_size[1]}")
        print(f"   大小: {size_kb:.0f} KB")
    finally:
        if os.path.exists(tmp_path):
            os.remove(tmp_path)


if __name__ == "__main__":
    main()
