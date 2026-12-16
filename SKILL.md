---
name: my-video-packaging
description: 电影级 AI 口播视频包装与自动剪辑专属工作流（基于 HyperFrames + GSAP + FFmpeg + macOS 本机中文逐字转写）。包含个人视觉品牌 Token、四步制作流程、四句防翻车规范、内置电影级音效库与导出前抽帧自检清单。
---

# 电影级 AI 视频包装与自动剪辑工作流 (`my-video-packaging`)

适用于口播视频包装、动效片头/信息卡片制作、爆款对标复刻与 **1080p 60fps** 成片导出。

## 环境前置（macOS Apple Silicon 实测）

- **渲染引擎**：`hyperframes`（全局 CLI）+ 本机 Google Chrome（设置 `export HYPERFRAMES_BROWSER_PATH="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"`，无需重复下载 headless shell）
- **媒体处理**：`ffmpeg` / `ffprobe`
- **中文逐字转写**：优先使用本 Skill 自带的 macOS 本机语音识别脚本 `scripts/transcribe_zh.swift`（离线零网速依赖，精确到每个字的起止秒数）

## 专属视觉品牌 Token（浅灰网格 × 荧光黄绿编辑风）

| Token | 默认值 | 用途 |
|---|---|---|
| `--canvas` | `#F5F7FA` + `40px` 浅灰网格线 | 2D 主画布底板 |
| `--brandLime` | `#DDFB39` / `#E4FF3B` | 关键词高亮底块、进度条、单行明亮字幕条 |
| `--brandInk` | `#111318` | 高对比度主标题、卡片描边、深色终端底板 `#0F1117` |
| `--accentPink` | `#FF3B6B` | 播放头、强调标签 |
| `--accentBlue` | `#2563EB` | 科技/节点主色 |
| **中文字体** | `@font-face` 绑定本地 `PingFang SC Semibold` + `Inter` / `JetBrains Mono` | 锐利无锯齿中文大字 + 等宽代码数字 |
| **人物安全窗（16:9）** | `left: 1388px; top: 84px; width: 476px; height: 846px; border-radius: 28px` | 完整承接 9:16 竖屏口播，零裁切 |
| **单行字幕安全区** | `left: 56px; width: 1284px; bottom: 42px` | 固定于左侧主舞台下方，**绝对不遮挡人脸** |

## 四步标准实操流程

### Step 1：原片预处理 + 逐字时间轴提取
1. 预处理口播原片（烘焙旋转角度、加密关键帧 `-g 30` 防逐帧定位卡顿、人声响度统一到 `-16 LUFS`）：
   ```bash
   bash scripts/prep_video.sh 原片.mp4 assets/koubo.mp4
   ```
2. 提取中文逐字时间戳（输出 `transcript.json`）：
   ```bash
   ffmpeg -y -i assets/koubo.mp4 -vn -ac 1 -ar 16000 /tmp/koubo.wav
   swiftc -parse-as-library -O scripts/transcribe_zh.swift -o /tmp/transcribe_zh
   /tmp/transcribe_zh /tmp/koubo.wav transcript.json
   ```

### Step 2：输出《视觉分镜表》
严禁一上来直接盲剪。先按口播逐字时间轴规划 4~6 幕分镜，明确：
- 时间段（如 `00:00 - 04:50`）
- 左侧 2D 舞台视觉形式（双卡对比 / 节点流程图 / 环形进度条 / macOS 终端代码 / 黑底大字收尾）
- 关键词出口的**毫秒级触发点**与对应音效类型

### Step 3：搭建 HyperFrames 工程 + 接入真实音效库
可直接使用本 Skill 内置模板 `templates/nana-editorial-16x9/` 与内置音效库 `assets/sfx/`：

| 音效文件 | 适用场景 | 推荐 `data-volume` |
|---|---|---|
| `pop.mp3` | 关键词卡片、气泡标签弹出 | `0.80 – 0.85` |
| `swoosh-quick.mp3` | 分镜切换、滑入滑出转场 | `0.72 – 0.78` |
| `transition-snap.mp3` | 章节切换、时间轴切入 | `0.78 – 0.85` |
| `sparkle.mp3` | 重点数据（100%、核心模型）高光弹出 | `0.72 – 0.75`（配 `data-fade-out="0.35"`） |
| `keyboard.mp3` | macOS 终端/代码行逐行出现 | `0.60 – 0.68` |
| `impact-cine.mp3` | 结尾金句/黑底大字重击 | `0.78 – 0.85`（配 `data-fade-out="0.50"`） |

> **音效防翻车红线**：人声响度为 `-16 LUFS` 时，SFX 的 `data-volume` 必须设在 `0.65 – 0.90` 区间，严禁低于 `0.35`（否则会被人声完全淹没听不见）。每个 `<audio>` 必须有唯一 `id`。

### Step 4：规范校验 + 关键帧抽帧自检 + 60fps 导出
1. 运行 HyperFrames 全量校验（要求 `lint` / `layout` / `audio` 均为 0 error）：
   ```bash
   hyperframes check --json
   ```
2. 抽取各幕关键帧做视觉自检（零文字溢出、零孤字换行、零元素撞车、零黑帧）：
   ```bash
   hyperframes snapshot --at 2.6,5.6,9.6,14.5,22.0,25.8 --out /tmp/qa_snaps
   ```
3. 全部修完后按 **1080p 60fps** 导出终版：
   ```bash
   hyperframes render --fps 60 --quality high -o output_60fps.mp4
   ```

## 四句防翻车核心规范（必须严格遵守）

1. **2D 画布实现立体感**：优先用 CSS 投影、圆角描边、分层卡片、SVG 动效实现立体层次，避免重型 WebGL 拖死渲染。
2. **关键词毫秒卡点 + 单行明亮字幕**：所有弹窗大字与 SFX 卡在关键词说出口那一毫秒（`±16ms`），绝不卡在句首；全片单行明亮字幕，绝不遮挡人脸。
3. **真实素材优先**：展示网页/工具界面时优先用真实截图或 1:1 录屏，不拿假图硬凑。
4. **先抽帧自检再 60fps 导出**：导出前必看 `contact-sheet.jpg`，确认无孤字换行、无遮挡、无黑帧后再出成片。
