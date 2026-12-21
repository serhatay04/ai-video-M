#!/usr/bin/env sh
# AI Creator Studio Master Skill - Cross-platform Check & Setup Script
# Usage:
#   sh .agent/skills/ai-creator-studio/scripts/setup.sh check
#   sh .agent/skills/ai-creator-studio/scripts/setup.sh install

set -e
MODE="${1:-check}"

echo "============================================================"
echo " AI Creator Studio - Master Skill Environment ($MODE)"
echo "============================================================"

if [ "$MODE" = "install" ]; then
  echo "[1/6] Activating find-skills..."
  npx -y skills add vercel-labs/skills --skill find-skills -g -y

  echo "[2/6] Installing yt-dlp & Whisper..."
  if command -v uv >/dev/null 2>&1; then
    command -v yt-dlp >/dev/null 2>&1 || uv tool install yt-dlp
    command -v whisper >/dev/null 2>&1 || uv tool install --python 3.12 openai-whisper --index https://download.pytorch.org/whl/cpu --index-strategy unsafe-best-match
  else
    pip install -U yt-dlp faster-whisper openai-whisper
  fi
  python -m pip install --quiet -U faster-whisper || python3 -m pip install --quiet -U faster-whisper

  echo "[3/6] Installing agent-browser, HyperFrames & GSAP..."
  command -v agent-browser >/dev/null 2>&1 || npm install -g agent-browser --no-audit --no-fund
  command -v hyperframes >/dev/null 2>&1 || npm install -g hyperframes gsap --no-audit --no-fund
  export SKILLS_CLONE_TIMEOUT_MS=600000
  export GIT_LFS_SKIP_SMUDGE=1
  npx -y skills add heygen-com/hyperframes --skill hyperframes --skill hyperframes-cli --skill hyperframes-registry --skill media-use -g -y

  echo "[4/6] Installing Earshot CLI + MCP + Skills..."
  if ! command -v earshot >/dev/null 2>&1; then
    if command -v uv >/dev/null 2>&1; then
      uv tool install --python 3.12 "earshot[mcp,measure,images,listen] @ git+https://github.com/Leonxlnx/earshot"
    else
      pip install "earshot[mcp,measure,images] @ git+https://github.com/Leonxlnx/earshot"
    fi
  fi
  npx -y skills add Leonxlnx/earshot -g -y

  echo "[5/6] Setting up Lemo Opuscar sparse library..."
  mkdir -p "$HOME/.agents/skills/lemo-opuscar/scripts"
  curl -fsSL "https://raw.githubusercontent.com/lemomo-ai/lemo-opuscar/main/plugin/skills/lemo-opuscar/SKILL.md" -o "$HOME/.agents/skills/lemo-opuscar/SKILL.md"
  curl -fsSL "https://raw.githubusercontent.com/lemomo-ai/lemo-opuscar/main/plugin/skills/lemo-opuscar/scripts/setup.sh" -o "$HOME/.agents/skills/lemo-opuscar/scripts/setup.sh"
  sh "$HOME/.agents/skills/lemo-opuscar/scripts/setup.sh" deps

  echo "[6/6] Cloning Blender Skills pack..."
  [ -d "$HOME/blender-skills/.git" ] || git clone --depth 1 https://github.com/arjun988/blender-skills.git "$HOME/blender-skills"
  curl -fsSL "https://raw.githubusercontent.com/ahujasid/mcp-for-blender/main/addon.py" -o "$HOME/blender-skills/blender-mcp-addon.py"
  if ! command -v mcp-for-blender >/dev/null 2>&1; then
    if command -v uv >/dev/null 2>&1; then uv tool install --python 3.12 mcp-for-blender
    else pip install -U mcp-for-blender; fi
  fi
fi

echo ""
echo "--- Verification Summary ---"
for cmd in node npm python git gh ffmpeg yt-dlp whisper agent-browser hyperframes earshot mcp-for-blender blender; do
  if command -v "$cmd" >/dev/null 2>&1; then
    printf "  [OK]      %-16s -> %s\n" "$cmd" "$(command -v "$cmd")"
  else
    printf "  [MISSING] %-16s\n" "$cmd"
  fi
done

[ -f "$HOME/.agents/skills/find-skills/SKILL.md" ] && echo "  [OK]      find-skills      -> $HOME/.agents/skills/find-skills" || echo "  [MISSING] find-skills"
[ -f "$HOME/lemo-opuscar/AGENTS.md" ] && echo "  [OK]      lemo-opuscar     -> $HOME/lemo-opuscar" || echo "  [MISSING] lemo-opuscar"
[ -d "$HOME/blender-skills/.claude/skills" ] && echo "  [OK]      blender-skills   -> $HOME/blender-skills" || echo "  [MISSING] blender-skills"
