param(
    [string]$TargetHome = $env:USERPROFILE,
    [switch]$SkipRules
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)

$RepoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$SkillsDst = Join-Path $TargetHome ".agents\skills"
$GeminiCfg = Join-Path $TargetHome ".gemini\config"
$AgentsFile = Join-Path $GeminiCfg "AGENTS.md"
$Utf8NoBom = [System.Text.UTF8Encoding]::new($false)

New-Item -ItemType Directory -Force -Path $SkillsDst | Out-Null

$SkillNames = @("viral-video-pipeline", "viral-copywriting", "alien-video-director")
foreach ($name in $SkillNames) {
    $src = Join-Path $RepoRoot "skills\$name"
    $dst = Join-Path $SkillsDst $name
    if (Test-Path -LiteralPath $dst) {
        Remove-Item -LiteralPath $dst -Recurse -Force
    }
    Copy-Item -LiteralPath $src -Destination $dst -Recurse -Force
    Write-Host "[OK] Installed skill: $dst"
}

# Sync bundled portable knowledge & IP library inside viral-video-pipeline\assets
$AssetsDst = Join-Path $SkillsDst "viral-video-pipeline\assets"
New-Item -ItemType Directory -Force -Path $AssetsDst | Out-Null

foreach ($folder in @("knowledge", "ip_library")) {
    $srcFolder = Join-Path $RepoRoot $folder
    $dstFolder = Join-Path $AssetsDst $folder
    if (Test-Path -LiteralPath $dstFolder) {
        Remove-Item -LiteralPath $dstFolder -Recurse -Force
    }
    Copy-Item -LiteralPath $srcFolder -Destination $dstFolder -Recurse -Force
    Write-Host "[OK] Synced portable asset bundle: $dstFolder"
}

if (-not $SkipRules) {
    New-Item -ItemType Directory -Force -Path $GeminiCfg | Out-Null
    $snippetPath = Join-Path $RepoRoot "rules\AGENTS.snippet.md"
    $snippet = [System.IO.File]::ReadAllText($snippetPath, $Utf8NoBom).Trim()
    $beginTag = "<!-- BEGIN:viral-video-skills -->"
    $endTag = "<!-- END:viral-video-skills -->"
    $wrapped = "$beginTag`r`n$snippet`r`n$endTag"

    if (Test-Path -LiteralPath $AgentsFile) {
        $existing = [System.IO.File]::ReadAllText($AgentsFile, $Utf8NoBom)
        $pattern = "(?s)" + [regex]::Escape($beginTag) + ".*?" + [regex]::Escape($endTag)
        if ($existing -match $pattern) {
            $updated = [regex]::Replace($existing, $pattern, [System.Text.RegularExpressions.MatchEvaluator]{ param($m) $wrapped })
        } else {
            $sep = if ($existing.TrimEnd().Length -gt 0) { "`r`n`r`n" } else { "" }
            $updated = $existing.TrimEnd() + $sep + $wrapped + "`r`n"
        }
    } else {
        $updated = $wrapped + "`r`n"
    }
    [System.IO.File]::WriteAllText($AgentsFile, $updated, $Utf8NoBom)
    Write-Host "[OK] Updated routing rules idempotently: $AgentsFile"
}

Write-Host ""
Write-Host "=== Dependency Check ==="
foreach ($cmd in @("python", "ffmpeg", "ffprobe")) {
    $found = Get-Command $cmd -ErrorAction SilentlyContinue
    if ($found) {
        Write-Host "[PASS] $cmd -> $($found.Source)"
    } else {
        Write-Host "[WARN] $cmd not found in PATH. Please install it before running video scripts."
    }
}

Write-Host ""
Write-Host "Done! Open Antigravity and start using viral-video-pipeline / viral-copywriting / alien-video-director."
