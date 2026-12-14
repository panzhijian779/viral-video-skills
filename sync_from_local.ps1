param(
    [string]$HubRoot = "E:\AI_Studio\04_视频风格工作流_Hub",
    [string]$LocalSkillsRoot = "$env:USERPROFILE\.agents\skills"
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)

$RepoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$Utf8NoBom = [System.Text.UTF8Encoding]::new($false)

function Sanitize-Markdown([string]$Path) {
    $raw = [System.IO.File]::ReadAllText($Path, $Utf8NoBom)
    $clean = $raw -replace 'C:\\Users\\[^\\]+\\AppData\\Local\\Temp', '%TEMP%'
    $clean = $clean -replace 'C:\\Users\\[^\\]+', '~'
    $clean = $clean -replace 'C:/Users/[^/]+', '~'
    [System.IO.File]::WriteAllText($Path, $clean, $Utf8NoBom)
}

Write-Host "Syncing knowledge base from $HubRoot ..."
Copy-Item -LiteralPath "$HubRoot\00_知识库_长期进化\L1_底层宪章与品控红线.md" -Destination "$RepoRoot\knowledge\L1_底层宪章与品控红线.md" -Force
Get-ChildItem -LiteralPath "$HubRoot\00_知识库_长期进化\L2_风格包与视文算子" -File | ForEach-Object {
    Copy-Item -LiteralPath $_.FullName -Destination ("$RepoRoot\knowledge\L2_风格包与视文算子\" + $_.Name) -Force
}
Copy-Item -LiteralPath "$HubRoot\00_知识库_长期进化\L3_拆片观察池_Staging\文案拆解观察池\00_爆款去红利归因与原子零件库.md" -Destination "$RepoRoot\knowledge\L3_拆片观察池_Staging\文案拆解观察池\00_爆款去红利归因与原子零件库.md" -Force
Copy-Item -LiteralPath "$HubRoot\02_发给Codex任务箱_Inbox\CODEX_QA_SCHEMA.md" -Destination "$RepoRoot\knowledge\CODEX_QA_SCHEMA.md" -Force

Get-ChildItem -LiteralPath "$RepoRoot\knowledge" -Recurse -Filter "*.md" | ForEach-Object { Sanitize-Markdown $_.FullName }

Write-Host "Syncing IP libraries..."
Get-ChildItem -LiteralPath "$HubRoot\01_IP角色库" -Directory | ForEach-Object {
    $dst = Join-Path "$RepoRoot\ip_library" $_.Name
    if (Test-Path -LiteralPath $dst) { Remove-Item -LiteralPath $dst -Recurse -Force }
    Copy-Item -LiteralPath $_.FullName -Destination $dst -Recurse -Force
}

Write-Host "Syncing validate_prompts.py..."
Copy-Item -LiteralPath "$LocalSkillsRoot\viral-video-pipeline\scripts\validate_prompts.py" -Destination "$RepoRoot\skills\viral-video-pipeline\scripts\validate_prompts.py" -Force

Write-Host "[OK] Knowledge, IP library, and shared validator synced into repo."
Write-Host "Note: Portable SKILL.md & init/extract/qa scripts keep cross-platform fallbacks; edit under skills\ directly if changed."
