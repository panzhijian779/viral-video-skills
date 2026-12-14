# viral-video-skills · 爆款口播改写到高燃外星人科普成片全流程技能套件

一套专为 **Antigravity + 即梦 HappyWan + Codex** 打造的端到端短视频生产技能包：从**拆解爆款口播改写 → 外星人高燃剧情分镜与运镜 → IP 形象/双声线/产品实拍 5 节点物理锁定 → Codex 并线生片与两级务实联审 → 词级字幕/卖点卡片/混音/16:9 & 9:16 双规格成片交付**，全程支持**零口令自动触发**。

---

## 一、包含内容

| 目录 | 说明 |
|---|---|
| `skills/viral-video-pipeline/` | **端到端总控技能**（6 阶段流水线 + 4 个人工卡点 + 4 个跨平台 Python 自动化脚本 + Codex/后期完整配方） |
| `skills/viral-copywriting/` | **纯文案轨技能**（去红利归因、三大情绪骨架 M1/M2/M3、7–8 拍量化节奏、查重雷达，零模型限制） |
| `skills/alien-video-director/` | **高燃视觉与 HappyWan 导演技能**（8 大视文算子、6 项导演硬检打勾表、5 节点锁 IP/声线/产品、左人右卡防越中线） |
| `knowledge/` | 经实战沉淀的 `L1` 底层宪章、`L2` 风格包/HappyWan 规范/后期贴片规范、`L3` 原子零件库与 `CODEX_QA_SCHEMA.md` |
| `ip_library/` | 两套即开即用的 AI 外星人搭档角色库（`外星人_星璃_与_林姐` 含高清定妆图+参考声线 WAV、`外星人_星律_与_阿满` 含定妆图） |
| `rules/AGENTS.snippet.md` | 零口令自动触发路由规则（安装脚本会自动幂等合并到目标电脑的 `~/.gemini/config/AGENTS.md`） |

---

## 二、在其他电脑上一键安装（2 行命令）

### Windows（PowerShell）

```powershell
git clone https://github.com/panzhijian779/viral-video-skills.git
powershell -NoProfile -ExecutionPolicy Bypass -File .\viral-video-skills\install.ps1
```

### macOS / Linux

```bash
git clone https://github.com/panzhijian779/viral-video-skills.git
bash ./viral-video-skills/install.sh
```

> **安装脚本会自动完成**：
> 1. 将三套技能复制到 `~/.agents/skills/`；
> 2. 将 `knowledge/` 与 `ip_library/` 打包到 `~/.agents/skills/viral-video-pipeline/assets/`，换电脑没有外接硬盘也能直接读取全部规范与角色定妆图/声线；
> 3. 以标记块方式**幂等合并**零口令路由规则进 `~/.gemini/config/AGENTS.md`（不破坏原有自定义规则）。

---

## 三、运行环境依赖（新电脑首次配置）

1. **Python 3.10+** 及常用库：
   ```bash
   pip install pillow numpy faster-whisper
   ```
   *(注：新电脑首次运行 `extract_whisper_words.py` 时加上 `--allow-download` 即可自动缓存 `faster-whisper-small` 离线语音模型。)*
2. **FFmpeg / FFprobe**：确保系统 `PATH` 可直接调用 `ffmpeg` 和 `ffprobe`。
3. **可选环境变量**：
   - 若新电脑连接了共享工作台硬盘，可设置 `VIRAL_VIDEO_HUB=<你的工作台目录>`，脚本与技能会优先读写你的外接工作台；未设置且无 `E:\AI_Studio` 时，默认自动使用内置知识库并在 `~/ViralVideoStudio/Projects/` 建项。

---

## 四、后续如何跨电脑同步更新

- **主力电脑有更新时**：在仓库目录运行 `.\sync_from_local.ps1` 同步最新知识库/IP 库，再 `git add . && git commit -m "update knowledge" && git push`。
- **其他电脑拉取最新版**：
  ```powershell
  cd viral-video-skills; git pull; .\install.ps1
  ```
