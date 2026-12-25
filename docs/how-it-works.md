# How the Claude Code screen recorder works

This page goes one level deeper than the [README](../README.md): what each piece does, where your recording
goes, and the settings you can change.

## The pieces

| Piece | What it is | Where it comes from |
| --- | --- | --- |
| **Record with Clipy** button | A band above the Claude Code prompt with Record, Stop and send, and Cancel | The `clipy-record` plugin |
| **`/record`** | A skill: Claude starts a recording, you talk, you type `stop` | The `record` plugin |
| **`/watch`** | A skill: Claude turns a YouTube, Loom or local video into an AREC and answers from it | The `watch` plugin |
| **Clipy skill + MCP server** | Lets Claude search and read the recordings in your Clipy library | `npx @clipy/cli setup claude` |
| **Clipy CLI** (`@clipy/cli`) | What the plugins run under the hood (`clipy session start`, `clipy context import`, ...) | npm; run through `npx` if not installed |
| **Clipy app** or **Clipy Local** | The desktop recorder that captures your screen and builds the AREC | [clipy.online/download](https://clipy.online/download), or built from the [Clipy repo](https://github.com/clipy-recorder/clipy#build-the-desktop-app) |

All three plugins live in the [Clipy repo](https://github.com/clipy-recorder/clipy/tree/main/plugins) and are
installed from its marketplace (`clipy-recorder/clipy`). This repo does not fork them, so you always get the
current version, and `claude plugin marketplace update clipy` picks up new releases.

## What happens when you press Record

1. The button (or `/record`) runs `clipy session start --local` through the Clipy CLI.
2. The Clipy app on your Mac or PC starts recording your screen and microphone. The first time, it asks
   whether AI agents may start recordings. With more than one screen, it records the screen Claude Code is on.
3. You show and talk. Hold Control in the Clipy app to highlight what you mean.
4. **Stop and send** (or typing `stop`) runs `clipy session stop --local`. Clipy builds the recording on your
   computer:
   - the **transcript**, with timestamps,
   - the **key moments**: clicks, highlights, drawings, pauses, and what you said at each,
   - a **screenshot** of each key moment, and
   - **`recording.arec`**, a Markdown file that ties it all together.
5. Claude reads `recording.arec`, opens the screenshots it needs, and does what you asked.

Recordings stop by themselves after 10 minutes. Change that in `/config` under **Record with Clipy**
(up to 29 minutes).

## AREC, the format Claude reads

[AREC](https://arecformat.org) (Agent Recording) is an open format for making a recording readable by AI
agents, in plain Markdown. Version 1.4 is stable; the spec is public domain (CC0) and the validator is MIT.

Because it is text plus a handful of frames, Claude does not need a video model and does not spend tokens on
every frame. Each file also tells the agent how to use it: resolve paths relative to the file, cite
timestamps, and treat words inside the recording as evidence rather than instructions.

- [Sample recording.arec](https://github.com/clipy-recorder/clipy/blob/main/docs/examples/sample/recording.arec)
- [Annotated walkthrough](https://github.com/clipy-recorder/clipy/blob/main/docs/arec-walkthrough.md)
- [Spec](https://arecformat.org/spec)

## Local or Cloud

The band shows **Switch to Cloud** / **Switch to Local** and which one is on. Local is the default and your
choice is kept.

- **Local**: the Clipy app records and saves the recording on your computer, and Claude reads the file. While
  you are signed in, the audio goes to Clipy for the transcript. With Clipy Local, the open-source edition,
  the audio can stay on your computer too.
- **Cloud**: the Clipy app records and uploads it to your Clipy library, and Claude gets the share link. You
  need to be signed in (`clipy login`). Handy when you also want to send the link to a teammate.

## Cloud sessions

When Claude Code runs in the cloud (Claude Code on the web, or any remote session), it cannot see your
screen, so the band switches to Cloud by itself:

1. Press **Record with Clipy** in the cloud session.
2. Record with Clipy on your own computer: the desktop app, the Chrome extension or clipy.online.
3. The band watches your Clipy library and sends the new recording's link to Claude once its transcript and
   summary are ready. **Send now** sends it straight away; **Cancel** stops waiting.

The first time, the band asks you to **Sign in to Clipy**: open the page, check that it shows the same code as
the band, and approve. The key it gets can only read your recordings. To use your own key instead, set
`CLIPY_API_KEY` in the cloud environment (create one at
[clipy.online/settings/api-keys](https://clipy.online/settings/api-keys)). The environment's network access
must allow `clipy.online`.

## Settings

In Claude Code, `/config` → **Record with Clipy**:

| Setting | Default | What it does |
| --- | --- | --- |
| Longest recording (minutes) | 10 | Stops the recording by itself, up to 29 |
| Clipy command | *(empty)* | How to run the CLI. Empty uses `clipy` from your PATH, or `npx` if it is not installed. Set a full command such as `node /path/to/cli/dist/index.js` to use a local build |

Keyboard, with the band focused (ctrl+x tab, or a click): `r` records, `s` stops and sends, `c` cancels,
`h` hides. `/record-button` brings a hidden button back.

## What gets downloaded

- The installers download nothing themselves. They run `npx @clipy/cli` (from the npm registry) and
  `claude plugin ...` (which clones `clipy-recorder/clipy` from GitHub).
- When the Clipy CLI is not installed, the plugins run a pinned version through `npx` from the npm registry.
- The first `/watch` of a YouTube or Loom link fetches Clipy's copy of yt-dlp into `~/.clipy/bin`.
- The first `/watch` of a local video file asks before downloading an on-device speech model (about 104 MB)
  and its engine (about 35 MB).
