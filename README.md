<p align="center">
  <img width="120" height="120" src="assets/clipy-logo.png" alt="Clipy logo">
</p>

<h1 align="center">Claude Code Screen Recorder</h1>

<p align="center">
  <b>Show Claude Code your screen instead of typing it out.</b><br>
  Press record, click around and talk it through, press stop. Claude Code gets what you said,
  what you clicked and a screenshot of each moment that matters, and gets to work.
</p>

<p align="center">
  <a href="#install-in-one-command">Install</a> ·
  <a href="#watch-the-90-second-setup">Video</a> ·
  <a href="#how-it-works">How it works</a> ·
  <a href="#faq">FAQ</a> ·
  <a href="docs/troubleshooting.md">Troubleshooting</a> ·
  <a href="https://github.com/clipy-recorder/clipy">Clipy on GitHub</a>
</p>

<p align="center">
  <a href="https://github.com/clipy-recorder/claude-code-screen-recorder/actions/workflows/ci.yml"><img src="https://github.com/clipy-recorder/claude-code-screen-recorder/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
  <a href="https://github.com/clipy-recorder/clipy"><img src="https://img.shields.io/github/stars/clipy-recorder/clipy?label=Clipy%20on%20GitHub&style=social" alt="Clipy on GitHub"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-Apache--2.0-blue" alt="License: Apache-2.0"></a>
  <img src="https://img.shields.io/badge/macOS%20%C2%B7%20Windows-supported-brightgreen" alt="macOS and Windows">
</p>

---

Some things are faster to show than to type: a bug that only happens after three clicks, a layout that is
off by a few pixels, a flow you want rebuilt. This repo sets up a **screen recorder for Claude Code** in one
command. It adds:

- a **● Record with Clipy** button above the Claude Code prompt,
- a **`/record`** command, and
- a **`/watch`** command so Claude can also watch a YouTube video, a Loom or a video file.

No prompt to write and no screenshots to paste. It works in the Claude Code terminal, the desktop app and
VS Code, on macOS and Windows. You choose where recordings go: with Clipy Local everything can stay on your
computer, and with the cloud option they go to your Clipy library.

It is powered by [**Clipy**](https://github.com/clipy-recorder/clipy), the open-source, AI-native screen
recorder (Apache-2.0). This repo is the setup kit: installers, docs and tests. The plugins themselves live in
the [Clipy repo](https://github.com/clipy-recorder/clipy/tree/main/plugins).

## Watch the 90-second setup

<a href="https://clipy.online/video/jq4rktjwisp4"><img src="assets/claude-setup-video.jpg" alt="Play the 90-second film: set up the Claude Code screen recorder in one line, then show Claude your screen with /record or the Record with Clipy button"></a>

[Play the film](https://clipy.online/video/jq4rktjwisp4): one command sets everything up, then the button or
`/record` does the rest. Claude can watch it too: hand it the
[agent-readable version](https://clipy.online/video/jq4rktjwisp4.arec).

## Install in one command

**macOS, Linux or WSL**

```bash
curl -fsSL https://raw.githubusercontent.com/clipy-recorder/claude-code-screen-recorder/main/install.sh | bash
```

**Windows (PowerShell)**

```powershell
irm https://raw.githubusercontent.com/clipy-recorder/claude-code-screen-recorder/main/install.ps1 | iex
```

Then **restart Claude Code**. That's it.

The installer checks for Node.js 18.17+ and Claude Code, then runs Clipy's own setup
(`npx @clipy/cli setup claude`), which:

1. signs you in to Clipy (a browser window opens; free to start, 7-day trial, no card),
2. installs the Clipy skill for Claude Code,
3. registers the Clipy MCP server, and
4. installs the Record button, `/record` and `/watch` plugins from the Clipy marketplace.

You also need the **Clipy app** open on your Mac or PC: [download it](https://clipy.online/download).
The installers are short; [read install.sh](install.sh) or [install.ps1](install.ps1) before you run them.
Re-running is safe.

<details>
<summary><b>No account? Use Clipy Local (open source, everything can stay on your machine)</b></summary>

```bash
curl -fsSL https://raw.githubusercontent.com/clipy-recorder/claude-code-screen-recorder/main/install.sh | bash -s -- --local
```

```powershell
$env:CLIPY_LOCAL = "1"; irm https://raw.githubusercontent.com/clipy-recorder/claude-code-screen-recorder/main/install.ps1 | iex
```

This installs the three plugins and skips the sign-in. Record with
[Clipy Local](https://clipy.online/docs/clipy-local), the open-source desktop app you build from the
[Clipy repo](https://github.com/clipy-recorder/clipy#build-the-desktop-app). It transcribes on your machine.

</details>

<details>
<summary><b>Prefer to do it by hand inside Claude Code?</b></summary>

This repo is a Claude Code plugin marketplace, so you can add it directly:

```text
/plugin marketplace add clipy-recorder/claude-code-screen-recorder
/plugin install clipy-record@claude-code-screen-recorder
/plugin install record@claude-code-screen-recorder
/plugin install watch@claude-code-screen-recorder
```

Each entry points at the plugin's folder in the [Clipy repo](https://github.com/clipy-recorder/clipy/tree/main/plugins),
so you get exactly the same plugins as from Clipy's own marketplace, which the installers use:

```text
/plugin marketplace add clipy-recorder/clipy
/plugin install clipy-record@clipy
/plugin install record@clipy
/plugin install watch@clipy
```

Pick one of the two marketplaces; installing from both gives you every command twice. The same commands
work from your shell as `claude plugin marketplace add ...` and `claude plugin install ...`.

</details>

<details>
<summary><b>Installer options</b></summary>

| install.sh | install.ps1 | What it does |
| --- | --- | --- |
| *(none)* | *(none)* | Full setup with the Clipy app: sign-in, skill, MCP server, plugins |
| `--local` | `-Local` or `CLIPY_LOCAL=1` | No account: plugins only, for Clipy Local |
| `--no-plugins` | `-NoPlugins` | Skill and MCP server only, no plugins |
| `--dry-run` | `-DryRun` | Print every command without running it |
| `CLIPY_CLI_VERSION=0.21.0` | `$env:CLIPY_CLI_VERSION="0.21.0"` | Pin the Clipy CLI version |

With `curl | bash`, pass flags after `bash -s --`. With PowerShell, use
`& ([scriptblock]::Create((irm <url>))) -Local`.

</details>

## Use it

**The button.** Press **● Record with Clipy** above the prompt, show Claude what you mean while you talk,
then press **Stop and send**. The recording reaches Claude as your next prompt. **Cancel** throws it away.

**The command.**

```text
/record fix the bug I'm about to show you
```

Claude starts recording. Show it and talk it through, then type `stop` (or `cancel`). Already recorded
something in Clipy? `/record path/to/recording.arec`.

**Any video.**

```text
/watch https://www.youtube.com/watch?v=<id> what are the setup steps?
/watch https://www.loom.com/share/<id> list every bug the speaker points out
/watch ./demo.mov summarize this
```

The first time, Clipy asks whether AI agents may start recordings. Allow it once and it remembers.

### Things to try

| You show Claude... | ...and say |
| --- | --- |
| A bug that needs a few clicks to reproduce | "Here's the checkout bug. Find the cause and fix it." |
| A UI that looks wrong | "The spacing on this card is off compared to the one above. Match them." |
| A flow in another app | "Rebuild this onboarding flow in our app, same steps." |
| A failing test run in your terminal | "Walk through why this fails and fix it." |
| A design in Figma, scrolled while you talk | "Implement this screen. I'll point at the tricky bits." |
| A teammate's Loom | `/watch <loom link> turn this feedback into a checklist and do it` |

## How it works

```text
 you press Record and talk         (Clipy app or Clipy Local on your Mac or PC)
        │
        ▼
 screen + mic recording            video saved on your computer
        │
        ▼
 transcript                        on your computer with Clipy Local,
        │                          through Clipy with the Clipy app
        ▼
 key moments                       your clicks, highlights, drawings, pauses,
        │                          and what you said at each one
        ▼
 screenshots                       one frame per key moment
        │
        ▼
 recording.arec  ──────────────►   Claude Code reads it and gets to work
```

Every recording becomes an [AREC](https://arecformat.org) file next to the video. In effect it turns video into
Markdown: the timestamped transcript, the key moments and links to a screenshot of each. Claude reads that file and opens
the screenshots it needs. It does not have to watch the whole video, so it is fast and cheap on tokens.

<img src="assets/bug-recording.png" alt="Clipy recording a checkout bug in Chrome, with the camera bubble and drawing tools">

An abridged, illustrative example of what Claude receives from a recording like this one:

```markdown
# Checkout total is wrong after removing a coupon

## Transcript
[00:00:02] So I add the coupon, the total drops to 40, that's right.
[00:00:09] Now I remove it... and the total stays at 40. It should go back to 50.

## Key moments
- 00:00:04  Clicks "Apply coupon"                    frames/000000004120.jpg
- 00:00:10  Clicks "Remove" next to SAVE10           frames/000000010480.jpg
- 00:00:12  Highlights the order total: "stays at 40" frames/000000012300.jpg
```

For a real file, see the [sample recording.arec](https://github.com/clipy-recorder/clipy/blob/main/docs/examples/sample/recording.arec)
and its [annotated walkthrough](https://github.com/clipy-recorder/clipy/blob/main/docs/arec-walkthrough.md).
More detail, including Local vs. Cloud mode and settings, is in [docs/how-it-works.md](docs/how-it-works.md).

## Requirements

| | |
| --- | --- |
| **OS** | macOS or Windows for screen recording. On Linux, `/watch` works fully; see [Linux and WSL](docs/troubleshooting.md#linux-and-wsl). |
| **Claude Code** | Terminal, desktop app or VS Code. The Record button needs 2.1.328 or later. |
| **Node.js** | 18.17 or later |
| **Recorder** | The [Clipy app](https://clipy.online/download) (free to start) or [Clipy Local](https://clipy.online/docs/clipy-local) (open source, no account) |

## Claude Code on the web and cloud sessions

A cloud session can't see your screen, so the Record button switches to **Cloud** by itself. Press it, then
record with Clipy on your computer (the app, the Chrome extension or clipy.online). The button watches your
Clipy library and sends the new recording's link to Claude once its transcript is ready. The first time, it
asks you to **Sign in to Clipy** with a code, and gets a key that can only read your recordings. The
environment's network access must allow `clipy.online`. Details in
[docs/how-it-works.md](docs/how-it-works.md#cloud-sessions).

## Privacy

You choose what leaves your computer:

- **Clipy Local** (open source, no account): everything can stay on your computer. It transcribes there, and
  Clipy sends nothing out unless you add a transcription or model provider yourself.
- **The Clipy app, button on Local** (the default) or `/record`: the video and screenshots stay on your
  computer. While you are signed in, the audio goes through Clipy to its speech provider, Deepgram, for the
  transcript. The transcript text, the names of what you clicked and a sample of pointer and key activity go
  through Clipy to its model provider, OpenRouter, to pick the key moments.
- **The Clipy app, button on Cloud**: the recording is uploaded to your Clipy library.

Whichever you choose:

- Claude receives the transcript and the screenshots it opens, not the video.
- The normal Clipy recording indicator is visible the whole time.

The full statement for each plugin is in the Clipy repo:
[Record button](https://github.com/clipy-recorder/clipy/tree/main/plugins/clipy-record#privacy),
[`/record`](https://github.com/clipy-recorder/clipy/tree/main/plugins/record#privacy),
[`/watch`](https://github.com/clipy-recorder/clipy/tree/main/plugins/watch#privacy).

## Why not just screenshots, or a browser recorder?

| | Screenshots | Browser-automation recorders | **This** |
| --- | --- | --- | --- |
| Records **your** real screen, any app | One frame at a time | A headless browser the agent drives | ✅ |
| Your voice, as a timestamped transcript | ❌ | ❌ | ✅ |
| Knows what you clicked and when | ❌ | Only what the script did | ✅ |
| One press to start, one to send | Paste each image | Write a script or scenario | ✅ |
| Claude reads it without a video model | ✅ | MP4 only | ✅ Markdown + frames |
| Watch YouTube, Loom and video files | ❌ | ❌ | ✅ `/watch` |

Browser recorders are great when you want Claude to film a page it is testing. This repo is for the other
direction: **you** showing Claude something.

## FAQ

**Can Claude Code see my screen?**
Claude's computer use lets Claude take screenshots and drive your computer itself. This is the other
direction: *you* show Claude something, at your pace, and talk it through. You record your screen with Clipy,
and Claude reads the recording's transcript, key moments and screenshots.

**How do I show Claude Code a bug?**
Press **● Record with Clipy** (or type `/record fix the bug I'm about to show you`), reproduce the bug while
you say what you expected, and press **Stop and send**. Claude gets the steps you clicked, what you said at
each one and a screenshot of each moment, so you don't have to write reproduction steps.

**Can Claude watch videos?**
Yes, with `/watch`: a YouTube link, a Loom link or a local video file. Claude Code turns it into a transcript
with key moments and answers with the timestamps that back each claim.

**Does Claude see the actual video?**
It reads the AREC file: the transcript, the timestamped key moments and the screenshots. The video stays on
your computer for you, or for Claude to open a specific moment if it needs to.

**Is it free?**
The plugins, the Clipy CLI, Clipy Local and this repo are free and open source (Apache-2.0). The hosted Clipy
app, with share links and search across your recordings, is free to start with a 7-day trial and no card.

**Do I need an account?**
Not with Clipy Local: use `--local`. The Clipy app needs a sign-in.

**Is my microphone recorded?**
Yes when *you* start with `/record` or the button, since you are talking Claude through it. Recordings an
agent starts on its own leave the mic off unless you ask.

**How long can a recording be?**
It stops by itself after 10 minutes. You can raise that to 29 minutes in `/config` under Record with Clipy,
or ask for longer when you use `/record`.

**Does it work in VS Code or the Claude desktop app?**
Yes. The button sits above the prompt in the terminal, the desktop app and the VS Code extension.

**Does it work with Codex, Cursor or Gemini CLI?**
Yes, the recorder does. See [Other agents](#other-agents).

**I already have a `/record` or `/watch` command from another plugin.**
Use the full names: `/record:record` and `/watch:watch`.

## Learn more

- [Clipy for Claude Code](https://clipy.online/for/claude-code): what Claude gets from a recording, with examples.
- [Can Claude see your screen?](https://clipy.online/learn/can-claude-see-your-screen) The ways that work, side by
  side.
- [Clipy for AI agents](https://clipy.online/for-agents): the same recording in Codex, Cursor and ChatGPT.

## Troubleshooting

Start with:

```bash
npx -y @clipy/cli@latest doctor
```

Common fixes: open the Clipy app and sign in; update it to 1.1.85 or later; on a Mac, allow Clipy under
**System Settings → Privacy & Security** (Screen Recording and Microphone); restart Claude Code after
installing. The full list, with Linux, WSL and cloud sessions, is in
[docs/troubleshooting.md](docs/troubleshooting.md).

## Uninstall

```bash
claude plugin uninstall clipy-record@clipy
claude plugin uninstall record@clipy
claude plugin uninstall watch@clipy
claude plugin marketplace remove clipy
claude mcp remove clipy --scope user
npx -y @clipy/cli@latest agents uninstall claude
```

## Other agents

The same recorder works with other coding agents:

```bash
npx @clipy/cli@latest setup codex      # or: cursor, windsurf, opencode
```

Just want Claude to watch YouTube, Loom or video files? The sibling repo
[claude-watch-video](https://github.com/clipy-recorder/claude-watch-video) installs `/watch` on its own, with no
account, for Claude Code, Codex, Cursor, Windsurf and OpenCode.

Gemini CLI has its own `/watch` extension:
[plugins/gemini-watch](https://github.com/clipy-recorder/clipy/tree/main/plugins/gemini-watch). Any agent
that reads files can read a `recording.arec`.

## Contributing

Issues and pull requests are welcome here for the installers and docs. For the recorder, the plugins and the
AREC format, head to the [Clipy repo](https://github.com/clipy-recorder/clipy): it has
[good first issues](https://github.com/clipy-recorder/clipy/issues?q=is%3Aissue+is%3Aopen+label%3A%22good+first+issue%22)
and [Discussions](https://github.com/clipy-recorder/clipy/discussions).

Run the tests with `bash tests/install.test.sh` (macOS and Linux) or
`pwsh -File tests/install.test.ps1` (Windows).

If this saved you some typing, a ⭐ on [Clipy](https://github.com/clipy-recorder/clipy) helps others find it.

## License

Apache-2.0. See [LICENSE](LICENSE).

---

<sub>This is an independent open-source project by Clipy. It is not affiliated with, endorsed by or sponsored
by Anthropic. Claude and Claude Code are trademarks of Anthropic, PBC.</sub>
