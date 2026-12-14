# 零口令自动技能路由（便携版 · viral-video-skills）

当用户发来爆款参考视频、脚本文档或产品图，或提到文案拆解/剧情分镜/即梦提示词/后期合片时，按以下规则自动匹配 `~/.agents/skills/` 下对应技能（优先级高于 `hyperframes` 等通用视频技能）：

- **发来爆款参考视频 / 脚本文档 + 产品实拍图，要求从文案改写一路做到剧情分镜、IP锁定、生片与后期贴片成片，或明确说“按我们的视频流程做 / 调用全流程技能”** → **立即自动读取并执行总控技能 `viral-video-pipeline`**（`~/.agents/skills/viral-video-pipeline/SKILL.md`）。
- **仅发来 `.doc` / `.mp4` / 文案截图 / 文字**，要求拆解爆款、提取脚本、改写带货或科普口播文案、查重打磨、对照原稿或起稿新纯文案 → **立即自动读取并执行 `viral-copywriting`**（`~/.agents/skills/viral-copywriting/SKILL.md`），纯文案阶段严禁混入视频模型限制。
- **已有定稿文案，要求做成剧情/画面/分镜**、强化脑洞与运镜、制作或锁定 IP 形象与声线、写即梦/HappyWan 提示词、派单或接单 Codex、多窗口并线生产、审核即梦原片或用产品图做后期贴片合片 → **立即自动读取并执行 `alien-video-director`**（`~/.agents/skills/alien-video-director/SKILL.md`）；除非用户明确要求写 HTML/代码动效，否则一律优先走此技能而非 `hyperframes`。
- **自动回显确认**：命中上述任一技能并读完 `SKILL.md` 后，在回复第一行用极简一句标注（如 `已自动匹配：viral-video-pipeline` / `已自动匹配：viral-copywriting` / `已自动匹配：alien-video-director`），让用户无需发任何启动口令。
