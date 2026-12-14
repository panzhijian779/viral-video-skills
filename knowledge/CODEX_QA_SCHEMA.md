# CODEX_QA_SCHEMA · Codex 视频画面与声音一审质检规范

> 每次生成并下载完即梦视频片段后，Codex 必须先使用多模态视频分析能力（Astra）对全片**画面 + 声音**执行一审初检，并将结构化 JSON 报告写入项目目录的 `03_即梦原始素材\qa_reports\<segId>_codex_qa.json`。

---

## 一、8 项必查维度（3 项声音 + 5 项画面）

### 声音部分（Audio）
1. **`dialogue_verbatim`（台词逐字核对）**：对照对应 `prompts/Sxx_prompt.txt` 原文，完整听写视频里实际听到的中文口播台词，标记任何漏字、错字、多字、吞字或串词；注意剧本中标记 `(不出字幕)` 的词在**音频中必须完整读出**。
2. **`voice_and_lipsync`（声线与口型）**：核查星律（低沉磁性冷静男声）与阿满（洪亮外放喜感男声）是否串音，以及说话时口型是否明显滞后、抢拍或闭嘴出声。
3. **`audio_purity`（声场纯净度）**：检查是否出现模型自带背景音乐（BGM）、电流底噪、爆音或尾音截断（提示词要求严格 `无背景音乐`，音乐留到后期混音）。

### 画面部分（Visual）
4. **`character_anchor`（人物固定锚定）**：
   - **星律**：银白色背头、修长精灵尖耳、右眼尾至太阳穴极细冰蓝微光纹路、炭黑色立领长风衣（领口与肩线镶冰蓝银白细边）、左手腕冰蓝发光科幻表。
   - **阿满**：微乱蓬松黑短发、淡淡熬夜黑眼圈、纯色明姜黄色宽松连帽卫衣（表面纯色无字）、深灰运动长裤。
5. **`hands_and_physics`（手部与物理交互）**：重点排查截停筷子、敲额头、道具拿捏/碰撞、手指数量与关节自然度、物体穿模或反物理漂浮。
6. **`frame_cleanliness`（画面纯净度）**：排查是否出现 AI 乱码文字、原生内嵌字幕、角标水印，或阿满卫衣胸口/道具表面出现多余字母与 Logo。
7. **`camera_and_pacing`（运镜与节拍）**：检查镜头推进是否符合时间轴，有无卡顿、鬼畜循环、黑屏掉帧或局部明显画面崩坏。
8. **`beat_and_space`（关键意象与笑点）**：核心数字意象（如 `7米`、`70%`、`90%` 等）与笑点定格表情是否清晰可用，画面是否留出足够的后期贴片空间。

---

## 二、三级判定硬性铁律（严禁蒙混标 `PASS`）

- **`PASS`**：全片该维度清晰合规，未发现任何可疑瑕疵。
- **`UNCERTAIN`（拿不准一律标此项）**：任何模棱两可、运动过快看不清手指、轻微口型延迟疑点或咬字含糊疑似吞字——**只要有一丝不确定，严禁硬标 `PASS`，必须标 `UNCERTAIN` 并附带精确的 `start_sec`–`end_sec` 时间段**，交由 Antigravity 二审抽帧精检。
- **`FAIL`**：明确不合格缺陷（台词漏错字、混入明显 BGM、卫衣印字/换装、明显鸡爪手/多指、严重崩脸）。

---

## 三、标准 JSON 输出格式（`<segId>_codex_qa.json`）

```json
{
  "segment_id": "S01",
  "video_path": "E:\\AI_Studio\\04_视频风格工作流_Hub\\03_项目工程_Projects\\20261213_诺特兰德舒亿加益生菌_试跑\\03_即梦原始素材\\S01_raw.mp4",
  "prompt_path": "E:\\AI_Studio\\04_视频风格工作流_Hub\\03_项目工程_Projects\\20261213_诺特兰德舒亿加益生菌_试跑\\01_剧本与分镜\\prompts\\S01_prompt.txt",
  "checked_by": "Codex",
  "checked_at": "ISO-8601",
  "overall_status": "PASS | NEEDS_ANTIGRAVITY_REVIEW | FAIL",
  "heard_transcript": "Codex完整听写出的视频口播逐字稿",
  "expected_dialogue_match": "EXACT | UNCERTAIN | MISMATCH",
  "checks": {
    "dialogue_verbatim": { "status": "PASS|UNCERTAIN|FAIL", "summary": "..." },
    "voice_and_lipsync": { "status": "PASS|UNCERTAIN|FAIL", "summary": "..." },
    "audio_purity": { "status": "PASS|UNCERTAIN|FAIL", "summary": "..." },
    "character_anchor": { "status": "PASS|UNCERTAIN|FAIL", "summary": "..." },
    "hands_and_physics": { "status": "PASS|UNCERTAIN|FAIL", "summary": "..." },
    "frame_cleanliness": { "status": "PASS|UNCERTAIN|FAIL", "summary": "..." },
    "camera_and_pacing": { "status": "PASS|UNCERTAIN|FAIL", "summary": "..." },
    "beat_and_space": { "status": "PASS|UNCERTAIN|FAIL", "summary": "..." }
  },
  "flagged_timestamps": [
    {
      "start_sec": 0.0,
      "end_sec": 3.0,
      "severity": "UNCERTAIN | FAIL",
      "category": "hands_and_physics",
      "observation": "具体现象描述",
      "needs_antigravity_check": true
    }
  ],
  "summary_for_antigravity": "给Antigravity的简短复核重点列表"
}
```
