# my-video-packaging

个人专属 **电影级 AI 口播视频包装与自动剪辑 Skill**（基于 **HyperFrames + GSAP + FFmpeg + macOS 本机中文逐字转写**）。

## 包含内容

- `SKILL.md`：完整四步剪辑包装流程、专属视觉品牌 Token、四句防翻车规范与校验清单
- `scripts/transcribe_zh.swift`：macOS 本机中文逐字时间戳转写工具（离线可用，精确到单字时间）
- `scripts/prep_video.sh`：口播原片一键预处理脚本（烘焙旋转角度 + 密关键帧 `-g 30` + 人声 `-16 LUFS` 响度统一）
- `assets/sfx/`：内置 7 个电影级 UI / 转场音效（`pop` / `swoosh-quick` / `whoosh-fast` / `transition-snap` / `sparkle` / `keyboard` / `impact-cine`）
- `templates/nana-editorial-16x9/`：可复用的 16:9 浅灰网格 × 荧光黄绿编辑风 HyperFrames 模板（5 幕分镜 + 顶部章节进度条 + 右侧 9:16 真人圆角窗 + 单行明亮字幕）

## 安装到 Antigravity / Claude Code / Codex

```bash
# 安装到 Antigravity 全局 Skills 目录
git clone https://github.com/wutong-good/my-video-packaging-skill.git ~/.gemini/config/skills/my-video-packaging
```

安装后直接在对话中说：
> 「用 `my-video-packaging` skill 帮我把这段口播视频包装成 60fps 成片」
