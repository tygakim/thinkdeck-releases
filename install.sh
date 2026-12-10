#!/bin/bash
# Thinkdeck installer for macOS (Apple silicon). No sudo, no Homebrew.
# Installs: Thinkdeck app, Claude Code CLI, Codex CLI, Node.js (for slides).
# Skips anything that is already installed. Changes nothing outside
# /Applications/Thinkdeck.app (or workaholic.app), ~/.local/bin, ~/.nvm and your shell profile.
set -u
say() { printf '\n\033[1m==> %s\033[0m\n' "$1"; }
ok() { printf '    ✓ %s\n' "$1"; }
fail() { printf '\n\033[31m✗ %s\033[0m\n' "$1"; exit 1; }

[ "$(uname -m)" = "arm64" ] || fail "Apple silicon(M1 이상) Mac만 지원합니다."
major=$(sw_vers -productVersion | cut -d. -f1)
[ "$major" -ge 13 ] || fail "macOS 13 이상이 필요합니다."
mkdir -p "$HOME/.local/bin"
export PATH="$HOME/.local/bin:$PATH"

say "1/5 Thinkdeck 앱"
APPS_DIR=${THINKDECK_APPS_DIR:-/Applications}
APPDIR=""   # the installed app: Thinkdeck.app (0.14.4+) or workaholic.app (earlier)
for n in Thinkdeck.app workaholic.app; do [ -d "$APPS_DIR/$n" ] && { APPDIR="$APPS_DIR/$n"; break; }; done
latest=$(curl -fsSL https://github.com/tygakim/thinkdeck-releases/releases/latest/download/latest.json 2>/dev/null | sed -n 's/.*"version" *: *"\([0-9.]*\)".*/\1/p' | head -1)
installed=""
[ -n "$APPDIR" ] && installed=$(defaults read "$APPDIR/Contents/Info" CFBundleShortVersionString 2>/dev/null)
older() { [ "$1" != "$2" ] && [ "$(printf '%s\n%s\n' "$1" "$2" | sort -V | head -1)" = "$1" ]; }
need=0
if [ -z "$installed" ]; then need=1
elif [ -n "$latest" ] && older "$installed" "$latest"; then
  printf '    지금 설치된 버전: %s, 최신: %s. 새 버전으로 바꿉니다.\n' "$installed" "$latest"; need=1
else ok "이미 최신입니다 ($installed). 앞으로는 앱이 스스로 업데이트합니다."; fi
if [ $need = 1 ]; then
  while pgrep -f "$APPS_DIR/(Thinkdeck|workaholic).app/Contents/MacOS/" >/dev/null 2>&1; do
    [ -n "${THINKDECK_NO_PROMPT:-}" ] && fail "Thinkdeck이 켜져 있습니다. ⌘Q로 끈 뒤 다시 실행하세요."
    printf '    Thinkdeck이 켜져 있습니다. Thinkdeck 창을 누르고 ⌘Q로 끈 뒤 Enter를 누르세요. '; read -r _ < /dev/tty || exit 1
  done
  tmp=$(mktemp -d)
  curl -fL --progress-bar -o "$tmp/t.dmg" https://github.com/tygakim/thinkdeck-releases/releases/latest/download/Thinkdeck-arm64.dmg || fail "다운로드 실패"
  hdiutil attach -nobrowse -quiet -mountpoint "$tmp/mnt" "$tmp/t.dmg" || fail "DMG를 열 수 없습니다"
  src=$(find "$tmp/mnt" -maxdepth 1 -name '*.app' -type d | head -1)
  [ -n "$src" ] || { hdiutil detach -quiet "$tmp/mnt"; fail "DMG 안에 앱이 없습니다"; }
  name=$(basename "$src"); stage="$APPS_DIR/.$name.installing"
  rm -rf "$stage"
  # Copy and check the new app first; the old app moves only after this works.
  ditto "$src" "$stage" && codesign --verify --deep --strict "$stage" 2>/dev/null \
    || { rm -rf "$stage"; hdiutil detach -quiet "$tmp/mnt"; fail "새 앱을 복사하거나 확인하지 못했습니다. 예전 앱은 그대로입니다."; }
  hdiutil detach -quiet "$tmp/mnt"; rm -rf "$tmp"
  leftover=""
  for n in Thinkdeck.app workaholic.app; do
    [ -d "$APPS_DIR/$n" ] || continue
    if ! mv "$APPS_DIR/$n" "$HOME/.Trash/${n%.app}-$installed-$(date +%s).app" 2>/dev/null; then
      # macOS can refuse (앱 관리). Same name: stop, old app stays. Other name: keep it, install the new one beside it.
      [ "$n" = "$name" ] && { rm -rf "$stage"; fail "예전 앱을 바꾸지 못했습니다 (macOS가 막음). 예전 앱은 그대로입니다. 응용 프로그램 폴더에서 $n 을 휴지통으로 옮긴 뒤 이 줄을 다시 실행하세요."; }
      leftover="$n"
    fi
  done
  mv "$stage" "$APPS_DIR/$name" || fail "새 앱을 제자리에 두지 못했습니다: $stage"
  APPDIR="$APPS_DIR/$name"
  [ -n "$leftover" ] && printf '    ! 예전 앱(%s)은 macOS가 막아서 그대로 남았습니다. 응용 프로그램 폴더에서 휴지통으로 옮겨 주세요.\n' "$leftover"
  if [ -n "$installed" ]; then ok "새 버전으로 바꿨습니다 ($(defaults read "$APPDIR/Contents/Info" CFBundleShortVersionString)). 예전 앱은 휴지통에 있고, 데이터는 그대로입니다."
  else ok "설치했습니다 ($(defaults read "$APPDIR/Contents/Info" CFBundleShortVersionString))."; fi
fi

say "2/5 Claude Code CLI와 로그인"
if [ -x "$HOME/.local/bin/claude" ] || command -v claude >/dev/null 2>&1; then
  ok "이미 설치되어 있습니다."
else
  curl -fsSL https://claude.ai/install.sh | bash || fail "Claude Code 설치 실패"
  ok "설치했습니다."
fi

ask() { # Enter = yes
  [ -n "${THINKDECK_NO_PROMPT:-}" ] && return 1
  printf '%s [Y/n] ' "$1"; read -r a < /dev/tty || return 1
  case "$a" in n|N|no) return 1;; *) return 0;; esac
}
ask_no() { # Enter = no
  [ -n "${THINKDECK_NO_PROMPT:-}" ] && return 1
  printf '%s [y/N] ' "$1"; read -r a < /dev/tty || return 1
  case "$a" in y|Y|yes|ㅇ) return 0;; *) return 1;; esac
}
trap : INT   # Ctrl-C stops only the running login, not this script
CLAUDE="$HOME/.local/bin/claude"; [ -x "$CLAUDE" ] || CLAUDE=$(command -v claude)
if "$CLAUDE" auth status >/dev/null 2>&1; then
  ok "Claude: 이미 로그인되어 있습니다."
elif ask "    Claude에 로그인합니다. 브라우저가 열리면 평소 쓰는 Claude 계정으로 로그인하고, 끝나면 이 창으로 돌아오세요. 시작할까요?"; then
  if "$CLAUDE" auth login < /dev/tty; then ok "Claude 로그인 완료."
  else printf '    ! Claude 로그인이 끝나지 않았습니다. 설치가 끝난 뒤 앱의 Settings → Claude → 로그인 버튼으로 해도 됩니다.\n'; fi
else
  printf '    - Claude 로그인을 건너뛰었습니다. 나중에 앱의 Settings → Claude → 로그인 버튼으로 하면 됩니다.\n'
fi
trap - INT

say "3/5 Codex CLI"
if [ -x "$HOME/.local/bin/codex" ] || command -v codex >/dev/null 2>&1; then
  ok "이미 설치되어 있습니다."
else
  tmp=$(mktemp -d)
  if curl -fL --progress-bar -o "$tmp/c.tgz" https://github.com/openai/codex/releases/latest/download/codex-aarch64-apple-darwin.tar.gz \
     && tar -xzf "$tmp/c.tgz" -C "$tmp" && bin=$(find "$tmp" -type f -name 'codex*' ! -name '*.tgz' | head -1) && [ -n "$bin" ] \
     && install -m 0755 "$bin" "$HOME/.local/bin/codex"; then ok "설치했습니다."
  else printf '    ! Codex를 설치하지 못했습니다. Codex는 선택이라 계속합니다.\n'; fi
  rm -rf "$tmp"
fi

say "4/5 Node.js (슬라이드용)"
[ -s "$HOME/.nvm/nvm.sh" ] && { export NVM_DIR="$HOME/.nvm"; . "$NVM_DIR/nvm.sh" >/dev/null 2>&1; }
if command -v node >/dev/null 2>&1 && [ "$(node -p 'process.versions.node.split(".")[0]')" -ge 20 ]; then
  ok "이미 설치되어 있습니다 ($(node -v))."
else
  export NVM_DIR="$HOME/.nvm"
  # nvm.sh only: no git, so no Command Line Tools popup.
  { [ -s "$NVM_DIR/nvm.sh" ] || { mkdir -p "$NVM_DIR" && curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.41.0/nvm.sh -o "$NVM_DIR/nvm.sh"; }; } \
    && . "$NVM_DIR/nvm.sh" && nvm install --lts >/dev/null 2>&1 && ok "설치했습니다 ($(node -v))." \
    || printf '    ! Node를 설치하지 못했습니다. 슬라이드 기능만 나중에 됩니다. 계속합니다.\n'
fi

say "5/5 슬라이드 엔진"
BIN="$APPDIR/Contents/MacOS/$(defaults read "$APPDIR/Contents/Info" CFBundleExecutable 2>/dev/null)"
[ -s "$HOME/.nvm/nvm.sh" ] && { export NVM_DIR="$HOME/.nvm"; . "$NVM_DIR/nvm.sh" >/dev/null 2>&1; }
appver=$(defaults read "$APPDIR/Contents/Info" CFBundleShortVersionString 2>/dev/null)
if [ -x "$BIN" ] && [ -n "$appver" ] && ! older "$appver" "0.14.3"; then
  printf '    받는 중입니다 (약 350 MB, 몇 분 걸립니다). 멈춘 것처럼 보여도 창을 닫지 마세요...\n'
  out=$("$BIN" --install-slide-engine | tail -1)
  case "$out" in *'"ok":true'*) ok "준비되었습니다.";;
    *) printf '    ! 엔진 설치가 끝나지 않았습니다. 앱을 처음 열면 앱이 다시 설치합니다.\n    (%s)\n' "$(printf '%s' "$out" | sed -n 's/.*"message" *: *"\([^"]*\)".*/\1/p')";; esac
else
  printf '    - 이 앱 버전은 엔진을 앱 안에서 설치합니다.\n'
fi

case ":$(zsh -lic 'echo $PATH' 2>/dev/null):" in *":$HOME/.local/bin:"*) ;; *)
  echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.zshrc" ;; esac

CODEX="$HOME/.local/bin/codex"; [ -x "$CODEX" ] || CODEX=$(command -v codex 2>/dev/null)
if [ -n "$CODEX" ] && ! "$CODEX" login status >/dev/null 2>&1; then
  say "Codex (선택)"
  trap : INT
  if ask_no "    ChatGPT 유료 계정으로 Codex도 쓰시나요? 쓰면 y, 아니면 그냥 Enter"; then
    if "$CODEX" login < /dev/tty; then ok "Codex 로그인 완료."
    else printf '    ! Codex 로그인이 끝나지 않았습니다. 나중에 앱의 Settings → Codex에서 해도 됩니다.\n'; fi
  else printf '    - 건너뛰었습니다. Claude만 써도 됩니다.\n'; fi
  trap - INT
fi

say "Thinkdeck을 엽니다"
[ -n "${THINKDECK_NO_PROMPT:-}" ] || open "$APPDIR"
cat <<'EOF'

    ✓ 설치가 끝났습니다. 이 터미널 창은 닫아도 됩니다.

    (드물게) macOS가 "열 수 없습니다"라고 막으면: 그 창에서 [완료] →
    시스템 설정 → 개인정보 보호 및 보안 → 아래쪽 "확인 없이 열기" → Mac 암호. 처음 한 번만입니다.
EOF
