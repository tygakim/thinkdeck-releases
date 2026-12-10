# Thinkdeck

Thinkdeck은 AI 에이전트와 대화하면서 문서와 슬라이드를 만드는 Mac 앱입니다.
이 저장소에는 설치 파일만 있습니다.

## 설치 (한 줄)

**응용 프로그램 → 유틸리티 → 터미널**을 열고 아래 한 줄을 붙여 넣은 뒤 Enter를 누르세요.

```sh
curl -fsSL https://raw.githubusercontent.com/tygakim/thinkdeck-releases/main/install.sh | bash
```

Thinkdeck 앱, Claude Code CLI, Codex CLI, Node.js, 슬라이드 엔진을 한 번에 설치하고 로그인까지 안내합니다. 이미 있는 것은 건너뛰고, 예전 버전의 앱은 새 버전으로 바꿉니다(데이터는 그대로).
관리자 암호(sudo)와 Homebrew가 필요 없습니다. 끝나면 화면에 나오는 대로 **로그인 두 가지**만 하면 됩니다.

Claude(데스크톱 앱 또는 Claude Code)에게 맡겨도 됩니다. 이 페이지 주소를 붙여 넣고
"이 README대로 Thinkdeck 설치해 줘"라고 쓰세요.

## 필요한 것

| 항목 | 필수 | 설명 |
| --- | --- | --- |
| Apple silicon Mac (M1 이상), macOS 13 이상 | 예 | |
| Claude Code CLI (본인 계정 로그인) | 예 (또는 Codex CLI) | Thinkdeck의 에이전트가 이 CLI로 일합니다 |
| Codex CLI | 아니요 | Codex를 쓸 때만 |
| Node.js 20 이상 | 슬라이드를 만들 때 | 슬라이드 엔진이 씁니다 |

## 스크립트 없이 직접 설치하기

1. [Thinkdeck-arm64.dmg](https://github.com/tygakim/thinkdeck-releases/releases/latest/download/Thinkdeck-arm64.dmg)를 받아서 엽니다.
2. Thinkdeck 아이콘(0.14.3까지는 `workaholic`)을 **Applications** 폴더로 끌어 놓습니다.
3. 응용 프로그램에서 Thinkdeck을 엽니다.
   - "확인되지 않은 개발자" 또는 "열 수 없습니다"라는 창이 나오면 **완료**를 누릅니다.
   - **시스템 설정 → 개인정보 보호 및 보안**으로 갑니다. 아래쪽 보안 항목에 Thinkdeck(또는 workaholic)이 차단되었다는 안내가 있습니다. 그 옆의 **확인 없이 열기**를 누릅니다. Mac 암호를 넣습니다.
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
- Do not delete or overwrite an installed app by hand (`/Applications/Thinkdeck.app`, or `/Applications/workaholic.app` before 0.14.4). The installer script updates an older copy safely: it copies and checks the new app first, then moves the old one to the Trash. App data is never touched.
- The person types passwords and signs in to accounts. Never ask them to paste a password or token to you.
- If a step fails, show the error and stop. Do not try workarounds that disable macOS security.

**Preferred path:** run the installer script. It installs the app, Claude Code CLI, Codex CLI and Node (via nvm, no sudo), and skips what exists:
```sh
curl -fsSL https://raw.githubusercontent.com/tygakim/thinkdeck-releases/main/install.sh | bash
```
If you can run shell commands (for example Claude Code), run it yourself after the person agrees. If you cannot (for example the Claude desktop chat), give the person that one line to paste into 터미널 (응용 프로그램 → 유틸리티 → 터미널), and ask them to paste back the last 20 lines of output.

After the script:
1. The person signs in to Claude: they run `~/.local/bin/claude`, sign in in the browser with their own account, and type `/exit`. This must be the person, not you.
2. Only if they use Codex: they run `~/.local/bin/codex login`.
3. Open the app: `open -a Thinkdeck` (or `open /Applications/workaholic.app` before 0.14.4). If macOS blocks it, guide the person: **시스템 설정 → 개인정보 보호 및 보안 → 확인 없이 열기**, then the Mac password. Once only.
4. In Thinkdeck: **설정 → 슬라이드 엔진 → 설치** if the engine is not installed yet.

If the script fails, show the error line and stop. Do not try workarounds that disable macOS security.

Done means: Thinkdeck opens, and a new chat gets a reply from Claude.
