#!/bin/bash
# Thinkdeck installer for macOS (Apple silicon). No sudo, no Homebrew.
# Installs: Thinkdeck app, Claude Code CLI, Codex CLI, Node.js (for slides).
# Skips anything that is already installed. Changes nothing outside
# /Applications/workaholic.app, ~/.local/bin, ~/.nvm and your shell profile.
set -u
say() { printf '\n\033[1m==> %s\033[0m\n' "$1"; }
ok() { printf '    ✓ %s\n' "$1"; }
fail() { printf '\n\033[31m✗ %s\033[0m\n' "$1"; exit 1; }

[ "$(uname -m)" = "arm64" ] || fail "Apple silicon(M1 이상) Mac만 지원합니다."
major=$(sw_vers -productVersion | cut -d. -f1)
[ "$major" -ge 13 ] || fail "macOS 13 이상이 필요합니다."
mkdir -p "$HOME/.local/bin"
export PATH="$HOME/.local/bin:$PATH"

say "1/4 Thinkdeck 앱"
if [ -d /Applications/workaholic.app ]; then
  ok "이미 설치되어 있습니다 (앱이 스스로 업데이트합니다)."
else
  tmp=$(mktemp -d)
  curl -fL --progress-bar -o "$tmp/t.dmg" https://github.com/tygakim/thinkdeck-releases/releases/latest/download/Thinkdeck-arm64.dmg || fail "다운로드 실패"
  hdiutil attach -nobrowse -quiet -mountpoint "$tmp/mnt" "$tmp/t.dmg" || fail "DMG를 열 수 없습니다"
  ditto "$tmp/mnt/workaholic.app" /Applications/workaholic.app || { hdiutil detach -quiet "$tmp/mnt"; fail "응용 프로그램 폴더에 복사하지 못했습니다"; }
  hdiutil detach -quiet "$tmp/mnt"; rm -rf "$tmp"
  ok "설치했습니다."
fi

say "2/4 Claude Code CLI"
if [ -x "$HOME/.local/bin/claude" ] || command -v claude >/dev/null 2>&1; then
  ok "이미 설치되어 있습니다."
else
  curl -fsSL https://claude.ai/install.sh | bash || fail "Claude Code 설치 실패"
  ok "설치했습니다."
fi

say "3/4 Codex CLI"
if [ -x "$HOME/.local/bin/codex" ] || command -v codex >/dev/null 2>&1; then
  ok "이미 설치되어 있습니다."
else
  tmp=$(mktemp -d)
  curl -fL --progress-bar -o "$tmp/c.tgz" https://github.com/openai/codex/releases/latest/download/codex-aarch64-apple-darwin.tar.gz || fail "Codex 다운로드 실패"
  tar -xzf "$tmp/c.tgz" -C "$tmp" || fail "Codex 압축 해제 실패"
  bin=$(find "$tmp" -type f -name 'codex*' ! -name '*.tgz' | head -1)
  [ -n "$bin" ] || fail "Codex 실행 파일을 찾지 못했습니다"
  install -m 0755 "$bin" "$HOME/.local/bin/codex"; rm -rf "$tmp"
  ok "설치했습니다 (~/.local/bin/codex)."
fi

say "4/4 Node.js (슬라이드용)"
if command -v node >/dev/null 2>&1 && [ "$(node -p 'process.versions.node.split(".")[0]')" -ge 20 ]; then
  ok "이미 설치되어 있습니다 ($(node -v))."
else
  export NVM_DIR="$HOME/.nvm"
  [ -s "$NVM_DIR/nvm.sh" ] || curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.41.0/install.sh | bash >/dev/null || fail "nvm 설치 실패"
  . "$NVM_DIR/nvm.sh" && nvm install --lts >/dev/null && ok "설치했습니다 ($(node -v))." || fail "Node 설치 실패"
fi

case ":$(zsh -lic 'echo $PATH' 2>/dev/null):" in *":$HOME/.local/bin:"*) ;; *)
  echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.zshrc" ;; esac

ask() { # Enter = yes
  [ -n "${THINKDECK_NO_PROMPT:-}" ] && return 1
  printf '%s [Y/n] ' "$1"; read -r a < /dev/tty || return 1
  case "$a" in n|N|no) return 1;; *) return 0;; esac
}

say "로그인 (본인 계정)"
CLAUDE="$HOME/.local/bin/claude"; [ -x "$CLAUDE" ] || CLAUDE=$(command -v claude)
if "$CLAUDE" auth status >/dev/null 2>&1; then
  ok "Claude: 이미 로그인되어 있습니다."
elif ask "    Claude에 로그인합니다. 브라우저가 열리면 로그인하고, 끝나면 이 창으로 돌아오세요. 시작할까요?"; then
  if "$CLAUDE" auth login < /dev/tty; then ok "Claude 로그인 완료."
  else printf '    ! Claude 로그인이 끝나지 않았습니다. 설치 줄을 다시 붙여 넣으면 여기부터 이어집니다.\n'; fi
else
  printf '    - Claude 로그인을 건너뛰었습니다. 설치 줄을 다시 붙여 넣으면 다시 묻습니다.\n'
fi
CODEX="$HOME/.local/bin/codex"; [ -x "$CODEX" ] || CODEX=$(command -v codex)
if "$CODEX" login status >/dev/null 2>&1; then
  ok "Codex: 이미 로그인되어 있습니다."
elif ask "    Codex(ChatGPT 계정)도 쓰시나요? 로그인하려면 Enter, 안 쓰면 n"; then
  if "$CODEX" login < /dev/tty; then ok "Codex 로그인 완료."
  else printf '    ! Codex 로그인이 끝나지 않았습니다.\n'; fi
else
  printf '    - Codex는 건너뛰었습니다. Claude만 써도 됩니다.\n'
fi

say "Thinkdeck을 엽니다"
[ -n "${THINKDECK_NO_PROMPT:-}" ] || open /Applications/workaholic.app
cat <<'EOF'
  macOS가 "열 수 없습니다"라고 막으면:
    1) 그 창에서 [완료]를 누르고
    2) 시스템 설정 → 개인정보 보호 및 보안 → 아래쪽 "확인 없이 열기"를 누른 뒤 Mac 암호를 넣으세요. (처음 한 번만)

  슬라이드를 만들려면: Thinkdeck → 설정 → 슬라이드 엔진 → 설치
EOF
