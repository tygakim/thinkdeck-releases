# Thinkdeck

Thinkdeck은 AI 에이전트와 대화하면서 문서와 슬라이드를 만드는 Mac 앱입니다.
이 저장소에는 설치 파일만 있습니다.

**가장 쉬운 설치:** Claude(데스크톱 앱 또는 Claude Code)에 이 페이지 주소를 붙여 넣고
"이 README대로 Thinkdeck 설치해 줘"라고 쓰세요. Claude가 아래 순서대로 안내합니다.

## 필요한 것

| 항목 | 필수 | 설명 |
| --- | --- | --- |
| Apple silicon Mac (M1 이상), macOS 13 이상 | 예 | |
| Claude Code CLI (본인 계정 로그인) | 예 (또는 Codex CLI) | Thinkdeck의 에이전트가 이 CLI로 일합니다 |
| Codex CLI | 아니요 | Codex를 쓸 때만 |
| Node.js 20 이상 | 슬라이드를 만들 때 | 슬라이드 엔진이 씁니다 |

## 직접 설치하기

1. [Thinkdeck-arm64.dmg](https://github.com/tygakim/thinkdeck-releases/releases/latest/download/Thinkdeck-arm64.dmg)를 받아서 엽니다.
2. `workaholic` 아이콘을 **Applications** 폴더로 끌어 놓습니다. 설치 후 이름은 Thinkdeck으로 보입니다.
3. 응용 프로그램에서 Thinkdeck을 엽니다.
   - "확인되지 않은 개발자" 또는 "열 수 없습니다"라는 창이 나오면 **완료**를 누릅니다.
   - **시스템 설정 → 개인정보 보호 및 보안**으로 갑니다. 아래쪽 보안 항목에 workaholic이 차단되었다는 안내가 있습니다. 그 옆의 **확인 없이 열기**를 누릅니다. Mac 암호를 넣습니다.
   - 이 과정은 처음 한 번만 합니다.
4. 터미널에서 Claude Code CLI를 설치하고 로그인합니다:
   ```sh
   curl -fsSL https://claude.ai/install.sh | bash
   ~/.local/bin/claude
   ```
   브라우저가 열리면 본인 Claude 계정으로 로그인합니다. 끝나면 `/exit`를 입력합니다.
5. Thinkdeck을 다시 엽니다. 슬라이드를 만들려면 Node.js를 설치한 뒤 **설정 → 슬라이드 엔진 → 설치**를 누릅니다.

업데이트는 앱이 알려 줍니다. **지금 재시작**을 누르면 됩니다.

---

## Message to agents

You are helping a person install Thinkdeck on their Mac. Follow these steps in order. The person may not use a terminal often: explain each step in one short sentence in their language (Korean by default), and give commands they can copy and paste in one block.

**Rules**
- Ask before each install. Do not use `sudo`. Do not change system settings yourself.
- Do not overwrite an existing `/Applications/workaholic.app`. If it exists, stop and tell the person that Thinkdeck is already installed.
- The person types passwords and signs in to accounts. Never ask them to paste a password or token to you.
- If a step fails, show the error and stop. Do not try workarounds that disable macOS security.

**If you can run shell commands** (for example Claude Code), run them yourself. **If you cannot** (for example the Claude desktop chat), give the person each block to paste into 터미널 (Terminal, in 응용 프로그램 → 유틸리티), and ask them to paste back the output.

1. Check the Mac:
   ```sh
   uname -m; sw_vers -productVersion; ls -d /Applications/workaholic.app 2>/dev/null; command -v claude || ls ~/.local/bin/claude 2>/dev/null; command -v node && node -v
   ```
   Need `arm64` and macOS 13 or later. Stop if `/Applications/workaholic.app` exists.
2. Install Thinkdeck from the DMG:
   ```sh
   curl -fL -o /tmp/Thinkdeck-arm64.dmg https://github.com/tygakim/thinkdeck-releases/releases/latest/download/Thinkdeck-arm64.dmg && \
   hdiutil attach -nobrowse -quiet -mountpoint /tmp/thinkdeck-dmg /tmp/Thinkdeck-arm64.dmg && \
   ditto /tmp/thinkdeck-dmg/workaholic.app /Applications/workaholic.app && \
   hdiutil detach -quiet /tmp/thinkdeck-dmg && rm /tmp/Thinkdeck-arm64.dmg && echo INSTALLED
   ```
3. Install the Claude Code CLI if step 1 found no `claude`:
   ```sh
   curl -fsSL https://claude.ai/install.sh | bash
   ```
   Then the person runs `~/.local/bin/claude` in Terminal, signs in in the browser with their own Claude account, and types `/exit`. This must be the person, not you.
4. Optional, for slides: if step 1 found no Node 20 or later, the person downloads the LTS macOS installer from https://nodejs.org and runs it (it asks for their Mac password). If Homebrew is installed, `brew install node` also works.
5. Open the app: `open /Applications/workaholic.app`. If macOS blocks it, guide the person: **시스템 설정 → 개인정보 보호 및 보안 → 확인 없이 열기** (next to the Thinkdeck/workaholic line), then enter the Mac password. Once only.
6. In Thinkdeck, for slides: **설정 → 슬라이드 엔진 → 설치** (about 355 MB).

Done means: Thinkdeck opens, and a new chat gets a reply from Claude.
