<#
.SYNOPSIS
  AI Creator Studio Master Skill - Dependency Checker & Automated Installer (Windows PowerShell)

.DESCRIPTION
  Checks or installs all CLI tools, Python packages, npm packages, and external skill libraries
  referenced by AI Creator Studio without bloating the Git repository.

.EXAMPLE
  pwsh -ExecutionPolicy Bypass -File .agent/skills/ai-creator-studio/scripts/setup.ps1 -Mode check
  pwsh -ExecutionPolicy Bypass -File .agent/skills/ai-creator-studio/scripts/setup.ps1 -Mode install
#>

param(
  [ValidateSet("check", "install")]
  [string]$Mode = "check"
)

$ErrorActionPreference = "Continue"

function Get-ToolVersion {
  param([string]$Cmd, [string[]]$VersionArgs = @("--version"))
  $found = Get-Command $Cmd -ErrorAction SilentlyContinue
  if (-not $found) { return $null }
  try {
    $out = & $Cmd @VersionArgs 2>&1 | Select-Object -First 1
    return ($out | Out-String).Trim()
  } catch {
    return "installed ($($found.Source))"
  }
}

Write-Host "============================================================" -ForegroundColor Cyan
Write-Host " AI Creator Studio - Master Skill Environment ($Mode)" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan

if ($Mode -eq "install") {
  Write-Host "`n[1/7] Checking / installing base CLI tools (ffmpeg, yt-dlp, agent-browser)..." -ForegroundColor Yellow
  if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) {
    winget install --id Gyan.FFmpeg -e --accept-source-agreements --accept-package-agreements
  }
  if (-not (Get-Command uv -ErrorAction SilentlyContinue)) {
    powershell -ExecutionPolicy Bypass -c "irm https://astral.sh/uv/install.ps1 | iex"
  }
  if (-not (Get-Command yt-dlp -ErrorAction SilentlyContinue)) {
    if (Get-Command uv -ErrorAction SilentlyContinue) { uv tool install yt-dlp }
    else { pip install -U yt-dlp }
  }
  if (-not (Get-Command agent-browser -ErrorAction SilentlyContinue)) {
    npm install -g agent-browser --no-audit --no-fund
  }

  Write-Host "`n[2/7] Activating Vercel find-skills..." -ForegroundColor Yellow
  npx -y skills add vercel-labs/skills --skill find-skills -g -y

  Write-Host "`n[3/7] Installing Whisper (faster-whisper + whisper CLI)..." -ForegroundColor Yellow
  pip install --quiet -U faster-whisper
  if (-not (Get-Command whisper -ErrorAction SilentlyContinue)) {
    if (Get-Command uv -ErrorAction SilentlyContinue) {
      uv tool install --python 3.12 openai-whisper --index https://download.pytorch.org/whl/cpu --index-strategy unsafe-best-match
    } else {
      pip install -U openai-whisper
    }
  }

  Write-Host "`n[4/7] Installing HyperFrames & GSAP + Core Skills..." -ForegroundColor Yellow
  if (-not (Get-Command hyperframes -ErrorAction SilentlyContinue)) {
    npm install -g hyperframes gsap --no-audit --no-fund
  }
  $env:SKILLS_CLONE_TIMEOUT_MS = "600000"
  $env:GIT_LFS_SKIP_SMUDGE = "1"
  npx -y skills add heygen-com/hyperframes --skill hyperframes --skill hyperframes-cli --skill hyperframes-registry --skill media-use -g -y

  Write-Host "`n[5/7] Installing Earshot CLI + MCP + Skills..." -ForegroundColor Yellow
  if (-not (Get-Command earshot -ErrorAction SilentlyContinue)) {
    if (Get-Command uv -ErrorAction SilentlyContinue) {
      uv tool install --python 3.12 "earshot[mcp,measure,images,listen] @ git+https://github.com/Leonxlnx/earshot"
    } else {
      pip install "earshot[mcp,measure,images] @ git+https://github.com/Leonxlnx/earshot"
    }
  }
  npx -y skills add Leonxlnx/earshot -g -y

  Write-Host "`n[6/7] Setting up Lemo Opuscar sparse library (~/lemo-opuscar)..." -ForegroundColor Yellow
  $lemoSkillDir = Join-Path $HOME ".agents\skills\lemo-opuscar"
  New-Item -ItemType Directory -Force -Path (Join-Path $lemoSkillDir "scripts") | Out-Null
  Invoke-WebRequest -Uri "https://raw.githubusercontent.com/lemomo-ai/lemo-opuscar/main/plugin/skills/lemo-opuscar/SKILL.md" -OutFile (Join-Path $lemoSkillDir "SKILL.md") -UseBasicParsing
  Invoke-WebRequest -Uri "https://raw.githubusercontent.com/lemomo-ai/lemo-opuscar/main/plugin/skills/lemo-opuscar/scripts/setup.sh" -OutFile (Join-Path $lemoSkillDir "scripts\setup.sh") -UseBasicParsing
  $shContent = [System.IO.File]::ReadAllText((Join-Path $lemoSkillDir "scripts\setup.sh")) -replace "`r`n", "`n"
  [System.IO.File]::WriteAllText((Join-Path $lemoSkillDir "scripts\setup.sh"), $shContent, (New-Object System.Text.UTF8Encoding $false))
  $gitSh = "C:\Program Files\Git\bin\sh.exe"
  if (Test-Path $gitSh) {
    & $gitSh "$($lemoSkillDir -replace '\\','/')/scripts/setup.sh" deps
  }

  Write-Host "`n[7/7] Setting up Blender Skills library (~/blender-skills)..." -ForegroundColor Yellow
  $blenderLib = Join-Path $HOME "blender-skills"
  if (-not (Test-Path (Join-Path $blenderLib ".git"))) {
    git clone --depth 1 https://github.com/arjun988/blender-skills.git $blenderLib
  }
  Invoke-WebRequest -Uri "https://raw.githubusercontent.com/ahujasid/mcp-for-blender/main/addon.py" -OutFile (Join-Path $blenderLib "blender-mcp-addon.py") -UseBasicParsing
  if (-not (Get-Command mcp-for-blender -ErrorAction SilentlyContinue)) {
    if (Get-Command uv -ErrorAction SilentlyContinue) { uv tool install --python 3.12 mcp-for-blender }
    else { pip install -U mcp-for-blender }
  }
}

Write-Host "`n--- Tool & Package Verification Matrix ---" -ForegroundColor Green

$checks = @()

$checks += [pscustomobject]@{ Component = "node"; Status = $(if ($v = Get-ToolVersion "node" @("-v")) { "OK" } else { "MISSING" }); Detail = $(if ($v) { $v } else { "Install Node.js 22.20+" }) }
$checks += [pscustomobject]@{ Component = "python"; Status = $(if ($v = Get-ToolVersion "python" @("--version")) { "OK" } else { "MISSING" }); Detail = $(if ($v) { $v } else { "Install Python 3.11+" }) }
$checks += [pscustomobject]@{ Component = "uv"; Status = $(if ($v = Get-ToolVersion "uv" @("--version")) { "OK" } else { "MISSING" }); Detail = $(if ($v) { $v } else { "Optional (recommended for MCP/tools)" }) }
$checks += [pscustomobject]@{ Component = "git / gh"; Status = $(if ($v = Get-ToolVersion "git" @("--version")) { "OK" } else { "MISSING" }); Detail = "$v | $(Get-ToolVersion 'gh' @('--version'))" }
$checks += [pscustomobject]@{ Component = "ffmpeg"; Status = $(if ($v = Get-ToolVersion "ffmpeg" @("-version")) { "OK" } else { "MISSING" }); Detail = $(if ($v) { $v } else { "winget install Gyan.FFmpeg" }) }
$checks += [pscustomobject]@{ Component = "yt-dlp"; Status = $(if ($v = Get-ToolVersion "yt-dlp" @("--version")) { "OK" } else { "MISSING" }); Detail = $(if ($v) { "yt-dlp $v" } else { "uv tool install yt-dlp" }) }

$fwVer = $null
try { $fwVer = (& python -c "import faster_whisper; print(faster_whisper.__version__)" 2>$null | Out-String).Trim() } catch {}
$wCli = Get-Command "whisper" -ErrorAction SilentlyContinue
$wDetail = @()
if ($fwVer) { $wDetail += "faster-whisper $fwVer" }
if ($wCli) { $wDetail += "whisper CLI ($($wCli.Source))" }
$checks += [pscustomobject]@{ Component = "whisper"; Status = $(if ($wDetail.Count -gt 0) { "OK" } else { "MISSING" }); Detail = $(if ($wDetail.Count -gt 0) { $wDetail -join " + " } else { "pip install faster-whisper" }) }

$checks += [pscustomobject]@{ Component = "agent-browser"; Status = $(if ($v = Get-ToolVersion "agent-browser" @("--version")) { "OK" } else { "MISSING" }); Detail = $(if ($v) { $v } else { "npm i -g agent-browser" }) }
$checks += [pscustomobject]@{ Component = "hyperframes"; Status = $(if ($v = Get-ToolVersion "hyperframes" @("--version")) { "OK" } else { "MISSING" }); Detail = $(if ($v) { "hyperframes $v" } else { "npm i -g hyperframes" }) }

$gsapVer = (& npm list -g gsap --depth=0 2>$null | Select-String "gsap@" | Out-String).Trim()
$checks += [pscustomobject]@{ Component = "gsap"; Status = $(if ($gsapVer) { "OK" } else { "MISSING" }); Detail = $(if ($gsapVer) { $gsapVer } else { "npm i -g gsap ( + template ready )" }) }

$checks += [pscustomobject]@{ Component = "earshot"; Status = $(if ($v = Get-ToolVersion "earshot" @("--version")) { "OK" } else { "MISSING" }); Detail = $(if ($v) { $v } else { "uv tool install earshot[mcp] @ git+https://github.com/Leonxlnx/earshot" }) }

$findSkillOk = Test-Path (Join-Path $HOME ".agents\skills\find-skills\SKILL.md")
$checks += [pscustomobject]@{ Component = "find-skills"; Status = $(if ($findSkillOk) { "OK" } else { "MISSING" }); Detail = $(if ($findSkillOk) { "~/.agents/skills/find-skills" } else { "npx skills add vercel-labs/skills --skill find-skills -g -y" }) }

$lemoOk = Test-Path (Join-Path $HOME "lemo-opuscar\AGENTS.md")
$lemoCoreOk = Test-Path (Join-Path $HOME "lemo-opuscar\.venv\.lemo-core")
$lemoVoiceOk = (Test-Path (Join-Path $HOME "lemo-opuscar\.venv\.lemo-voice")) -and (Test-Path (Join-Path $HOME "lemo-opuscar\core\tts\kokoro-v1.0.onnx"))
$lemoMusicOk = Test-Path (Join-Path $HOME "lemo-opuscar\.venv\.lemo-music")
$checks += [pscustomobject]@{ Component = "lemo-opuscar"; Status = $(if ($lemoOk) { "OK" } else { "MISSING" }); Detail = $(if ($lemoOk) { "~/lemo-opuscar (core: $lemoCoreOk, voice: $lemoVoiceOk, music: $lemoMusicOk)" } else { "Run setup.sh" }) }

$blenderSkillsOk = Test-Path (Join-Path $HOME "blender-skills\.claude\skills\blender-director\SKILL.md")
$blenderMcpExe = Get-Command "mcp-for-blender" -ErrorAction SilentlyContinue
$blenderExe = Get-Command "blender" -ErrorAction SilentlyContinue
if (-not $blenderExe) {
  $blenderExe = Get-ChildItem "C:\Program Files\Blender Foundation" -Filter "blender.exe" -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
}
$blenderAppDetail = if ($blenderExe) { "Installed ($($blenderExe.Directory.Name))" } else { "Not installed (manual step)" }
$blenderMcpDetail = if ($blenderMcpExe) { "mcp-for-blender OK" } else { "mcp-for-blender MISSING" }
$checks += [pscustomobject]@{ Component = "blender-skills"; Status = $(if ($blenderSkillsOk) { "OK" } else { "MISSING" }); Detail = $(if ($blenderSkillsOk) { "94 skills in ~/blender-skills | Blender: $blenderAppDetail | $blenderMcpDetail" } else { "git clone https://github.com/arjun988/blender-skills ~/blender-skills" }) }

$checks | Format-Table -AutoSize
