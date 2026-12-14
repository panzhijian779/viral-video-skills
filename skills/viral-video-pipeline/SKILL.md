---
name: viral-video-pipeline
description: 零口令自动触发（端到端全流程总控，优先级高于 hyperframes）：当用户发来爆款参考视频（.mp4）、脚本文档（.doc/截图/文本）或产品实拍图，要求从爆款文案拆解改写一路做到外星人高燃剧情分镜、IP形象与双声线锁定、即梦HappyWan与Codex并线生片、两级联审、后期贴片字幕剪辑与16:9/9:16双规格成片交付，或直接点名调用全流程视频技能时，自动优先读取并执行本技能。
---

# 爆款口播改写到高燃科普成片 · 端到端全流程技能（`viral-video-pipeline`）

> **便携式两级路径自动探测（跨电脑开箱即用）**：
> - **知识库与 IP 库定位**：优先检查环境变量 `$VIRAL_VIDEO_HUB` 或本地是否挂载 `E:\AI_Studio\04_视频风格工作流_Hub`；若其他电脑无外接工作台，**自动无缝读取内置随包资产** `~/.agents/skills/viral-video-pipeline/assets/knowledge/` 与 `~/.agents/skills/viral-video-pipeline/assets/ip_library/`。
> - **项目工位目录**：`init_project.py` 自动优先使用本地 Hub 的 `03_项目工程_Projects/`，无 Hub 时自动建在 `~/ViralVideoStudio/Projects/`。
> - **双轨绝对解耦铁律**：第 1 阶段（纯文案）必须 100% 屏蔽视频生成模型限制；口播原稿经用户确认锁定后进入第 3–5 阶段**一字不改**。  
> - **4 个唯一人工卡点**：① 锁纯文案 → ② 锁 IP 形象（复用老 IP 自动跳过）→ ③ 审高燃分镜 → ④ 预览成片定稿/微调/归档。卡点之间全部自动推进，不反复打断用户。

---

## Stage 0 · 自动建项与多窗口防撞隔离

1. 调用 [`init_project.py`](./scripts/init_project.py) 自动建项并归集产品实拍图（脚本内置 Hub → `~/ViralVideoStudio/Projects` 自动回退）：
   ```bash
   python ~/.agents/skills/viral-video-pipeline/scripts/init_project.py --name "<产品名>" --ip "<IP名或待定>" --product-images "<图1>" "<图2>"
   ```
2. 确认生成标准 5 目录（`01_剧本与分镜/prompts`、`02_IP形象设定`、`03_即梦原始素材/qa_reports`、`04_后期贴片与音频/product_assets` & `overlays`、`05_剪辑输出`）与 `job_state.json`。
3. 多窗口并行起草不同产品时，各自使用独立项目目录、独立即梦画布 `projectId`、独立 `TASK_XXX_<项目简称>.md`，并在 `active_tasks.json` 登记，禁止覆写单个 `current_task.json`。

---

## Stage 1 · 纯文案拆解改写（委托 `viral-copywriting`）

1. **必须先读取** `~/.agents/skills/viral-copywriting/SKILL.md` 及知识库（优先本地 Hub，否则读 `~/.agents/skills/viral-video-pipeline/assets/knowledge/`）：
   - `L2_风格包与视文算子/爆款文案骨架与情绪模型.md`
   - `L3_拆片观察池_Staging/文案拆解观察池/00_爆款去红利归因与原子零件库.md`
2. 若用户发来的是爆款参考 `.mp4` 原片，先运行 [`extract_whisper_words.py`](./scripts/extract_whisper_words.py) 提取原始口播文本（新电脑首次运行时可加 `--allow-download` 缓存 `small` 模型）：
   ```bash
   python ~/.agents/skills/viral-video-pipeline/scripts/extract_whisper_words.py --inputs "<参考.mp4>" --output "<临时json>"
   ```
3. 严格执行 `viral-copywriting` 的四步出稿与 4 层预检漏斗：剥离非文案红利 → 重新立切口（不逐句顺改偷懒、不造生僻词也不设死禁词）→ 套用 M1/M2/M3 骨架与 7–8 拍公式 → 体量对齐原爆款 `±5%`、核心大比喻 `≤ 2` 个、人群语境分流、左右逐拍对照并查重雷达参考。
4. **【人工卡点 1】**：发出「原稿 vs 新稿左右对照 + 纯口播稿」，用户确认后按纯汉字实算切分入 `01_剧本与分镜/00_原脚本核对稿.md`（标清 `(不出字幕)` 敏感词），**此后一字不改**。

---

## Stage 2 · IP 形象 + 双声线 + 产品实拍第 5 节点锁定

1. 优先复用 `01_IP角色库/`（或内置 `~/.agents/skills/viral-video-pipeline/assets/ip_library/`）既有成熟 IP（`外星人_星璃_与_林姐`、`外星人_星律_与_阿满`），读取其 `角色锚点卡.md`、单人定妆图与参考声线 WAV。
2. 需建新 IP 时，使用 `image-generator` 生成单人纯底定妆图（外星人需具鲜明非人科幻特征，地球人高度贴合目标受众），审核定妆后落盘 `角色锚点卡.md`。
3. 只要项目有官方实拍产品正面图，即指定为**第 5 参考节点**（构成 `2 人图 + 1 产品图 + 2 声线 = 5 节点`），彻底消灭透明瓶/错色瓶漂移。
4. **【人工卡点 2】**：复用既有 IP 直接跳过本卡点；新建 IP 须由用户确认定妆图后推进。

---

## Stage 3 · 外星人高燃分镜 + HappyWan 提示词 + 程序双验（委托 `alien-video-director`）

1. **动笔前强制 `read_file` 重读原文**（优先本地 Hub，不存在则读 `~/.agents/skills/viral-video-pipeline/assets/knowledge/` 与 `assets/ip_library/`）：
   - `~/.agents/skills/alien-video-director/SKILL.md`
   - `L1_底层宪章与品控红线.md`
   - `L2_风格包与视文算子/` 下三份视觉/HappyWan/贴图规范
   - 对应 IP 的 `角色锚点卡.md` 原文
2. 先编写分镜设计稿（严守 8 大视文算子、每幕纯汉字实算 `6.0–6.8 字/秒` 对应 14–22s、前 3 秒生理级爆发+外星物理突袭、每 6–8 秒 1 次脑洞奇观、每幕 `≥ 3` 种动态运镜、单镜 `≤ 3.5–4.0s`、冷瓷角色护脸冷白正面轮廓光、桌面纯色磨砂无标瓶、后半段「左人右卡」严禁连续两镜空墙站桩且主体/瓶身锁死画左 `38%–45%` 不越中线），文末强制附上 **《6 项导演硬检打勾表》**。
3. **【人工卡点 3】**：用户审核通过分镜设计稿后，生成 `01_剧本与分镜/prompts/Sxx_prompt.txt`。
4. **交稿前程序双检**（零报错才准派单 Codex）：
   ```bash
   python ~/.agents/skills/viral-video-pipeline/scripts/validate_prompts.py --script "<00_原脚本核对稿.md>" --prompts-dir "<prompts目录>" --require-nodes "<nodeId列表>" --require-words "<必现锚点词>" --ban-words "<禁用漂移词>"
   dreamina-canvas node create video --mode m2v --dry-run --format json ...
   ```

---

## Stage 4 · Codex 派单、双声线锁定、云端并线与两级务实联审

1. 按 [codex_task_template.md](./references/codex_task_template.md) 写任务书、登记 `active_tasks.json`，向用户输出单句标准 Codex 派单口令。
2. **首跑 vs 批量分流**：
   - **新 IP 首跑**：仅挂 `2 人图` 先跑 `S01` 验真，过审无 BGM 后立即用 `ffmpeg` 裁取各主角 `2.5–6.5s` 纯单人干声 WAV（`read_file` 实听确认）上传画布音频节点，后续 `S02–S0N` 全挂 `图 + 音（+ 产品图）`。
   - **成熟 IP / 节点已锁**：顺序 `node create`（不带 `--run`）与 `node quote` 校验预算（默认单段 `≤120–150`、扣后余额 `≥2000`）→ 快速确认并线至即梦云端同时渲染 → 立即保存 `submitId`（遇 `40011` 只准 `operation wait` 绝不重提；遇 `serviceCode: 1` 绝不复用旧失败节点）→ Windows 先下载至 `%TEMP%` 纯英文临时路径再 `shutil.copy2` 归档项目目录并校验 SHA-256（防 `40019`）。
3. **两级务实联审（防浪费积分盲目重跑）**：
   - 一审（按 `CODEX_QA_SCHEMA.md` 产出 `qa_reports/*_codex_qa.json`）：480P 瓶标微字糊化或个别单字发音偏音仅标 `UNCERTAIN`，不判硬 `FAIL`。
   - 二审（抽帧 + 实听复核）优先采用 **0 积分挽救**：结尾空墙可跨版本裁切拼接反应镜、瓶身微越中线可左移画面+虚化延展墙面、画外音个别错字可用本地 `IndexTTS-2.5` 局部气口补音。

---

## Stage 5 · 后期贴片、词级字幕、可选 0 积分修音与双规格成片

按 [post_production_guide.md](./references/post_production_guide.md) 执行：
1. 运行 [`extract_whisper_words.py`](./scripts/extract_whisper_words.py) 提取词级时间戳，切分 100% 逐字匹配的 `ASS` 字幕（隐藏 `(不出字幕)` 敏感词），代码强断言 `assert stripped == expected`。
2. PIL 生成透明底 RGBA 卖点实证卡片（版式 A–F，单卡 `≤ 28` 字，底部 `Y ≤ 82%`），FFmpeg `0.18s` 侧滑淡入叠至右侧留白区。
3. FFmpeg 标准化各幕为 `1920×1080` / `60fps` / `yuv420p` / `setsar=1` / `-14 LUFS`，叠入 `<520Hz` 温和弦乐和声底垫与转场/出卡 SFX（个别画外音错读按需启用 `IndexTTS-2.5` 局部修音）。
4. 导出 `16:9` 横屏主版 + `9:16` 竖屏抖音电影框版至 `05_剪辑输出/`。
5. 运行 [`make_qa_contact_sheet.py`](./scripts/make_qa_contact_sheet.py) 导出抽帧联系表及音频切片，调用 `read_file` **亲眼看图 + 亲耳听音**验收通过后弹出桌面预览。
6. **【人工卡点 4】**：交付双规格成片链接与摘要，由用户拍板微调或定稿归档。

---

## Stage 6 · 定稿归档与知识进化

用户确认定稿后，归档成品并清理中间缓存；将本次验证有效的镜头与剪辑规律写入知识库观察池，满足 **「跨视频复现 ≥3 条 + 因果清晰 + 无红线冲突 + 实测过关」** 四道门控后晋升长期规范。
