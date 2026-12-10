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

cat <<'EOF'

==> 설치가 끝났습니다. 남은 일은 로그인 두 가지입니다 (본인 계정).

  1) Claude 로그인: 터미널에 아래를 입력하고, 브라우저에서 로그인한 뒤 /exit 를 입력합니다.
       ~/.local/bin/claude

  2) Codex 로그인 (Codex를 쓸 때만): 터미널에 아래를 입력하고 브라우저에서 로그인합니다.
       ~/.local/bin/codex login

  3) 응용 프로그램에서 Thinkdeck(workaholic)을 엽니다.
     macOS가 막으면: 시스템 설정 → 개인정보 보호 및 보안 → "확인 없이 열기"

  슬라이드: Thinkdeck → 설정 → 슬라이드 엔진 → 설치
EOF
