# Troubleshooting

Start here. It checks your key, the Clipy app connection and local mode, and prints a fix for anything that
is missing:

```bash
npx -y @clipy/cli@latest doctor
```

Using Clipy Local with no account? Run `npx -y @clipy/cli@latest doctor --local` instead. The full `doctor`
shows `FAIL auth` without an account, which is expected.

## Installing

**"Node.js 18.17.0 or later is needed"**
Install or update Node.js from [nodejs.org](https://nodejs.org). On a Mac: `brew install node`. On Windows:
`winget install OpenJS.NodeJS.LTS`. Open a new terminal afterwards.

**"Claude Code was not found on your PATH"**
Install Claude Code first ([setup guide](https://code.claude.com/docs/en/setup)) and check that `claude --version` works in
the same terminal.

**The sign-in hangs, or `curl | bash` doesn't wait for me**
The installer hands the sign-in step your terminal even when piped. If your terminal doesn't allow that, run
it from a file:

```bash
curl -fsSL https://raw.githubusercontent.com/clipy-recorder/claude-code-screen-recorder/main/install.sh -o install.sh
bash install.sh
```

**PowerShell says running scripts is disabled**
`irm ... | iex` is not affected by the execution policy. If you downloaded `install.ps1` as a file, run
`powershell -ExecutionPolicy Bypass -File install.ps1`.

**I don't see the button, `/record` or `/watch`**
Restart Claude Code after installing. Then check that the plugins are enabled:

```bash
claude plugin list
```

You should see `clipy-record@clipy`, `record@clipy` and `watch@clipy` as enabled. The button needs Claude
Code 2.1.328 or later (`claude --version`). If you hid the button, `/record-button` brings it back.

**Another plugin already has `/record` or `/watch`**
Use the full names, `/record:record` and `/watch:watch`.

## Recording

**"Clipy is not open" / nothing happens when I press Record**
Open the Clipy app (or Clipy Local) and try again. The app must be running on the same computer as Claude
Code.

**The command seems to wait forever the first time**
Clipy asks once whether AI agents may start recordings. Look for that dialog and allow it.

**"Agent recordings were declined"**
You said no to that dialog earlier. The message tells you how to turn it back on in the Clipy app.

**The app can't keep a recording**
Update the Clipy app to 1.1.85 or later.

**Mac: black recording, or no transcript**
Allow Clipy under **System Settings → Privacy & Security → Screen Recording** and **→ Microphone**, then quit
and reopen Clipy.

**The transcript is empty**
Check that the microphone is allowed and that the right input is selected in the Clipy app. The button and
`/record` always record the mic.

**It recorded the wrong screen**
With more than one screen, Clipy records the screen Claude Code is on. If your terminal and editor are on
different screens, move the Claude Code window to the screen you want to record.

**The recording stops after 10 minutes**
That's the default. Raise it in `/config` under **Record with Clipy** (up to 29 minutes).

## Linux and WSL

Screen recording goes through the Clipy desktop app, which runs on macOS and Windows.

- **Linux:** `/watch` works fully (YouTube, Loom and local files). For screen recording, run Claude Code on a
  Mac or Windows PC. To record from the command line, `clipy record --local --mic` works on a Linux
  desktop; see [Self-hosting in the Clipy repo](https://github.com/clipy-recorder/clipy#self-hosting). Hand
  the printed `recording.arec` path to Claude.
- **WSL:** for the Record button and `/record`, run Claude Code natively on Windows (PowerShell or the Claude
  desktop app) with the Clipy app open. Inside WSL, `/watch` works.
- **Servers and CI:** to record a web page headlessly, use `clipy record --local --url <page>`.

## Cloud sessions (Claude Code on the web)

**"Sign in to Clipy" appears in a cloud session**
Expected the first time. Open the page, check that the code matches the one on the band, and approve.

**The band never sends the recording**
It waits until the recording's transcript and summary are ready. Press **Send now** to send the link
immediately. Check that the cloud environment's network access allows `clipy.online`.

**I'd rather use an API key**
Set `CLIPY_API_KEY` in the cloud environment. Create one at
[clipy.online/settings/api-keys](https://clipy.online/settings/api-keys).

## Still stuck?

[Open an issue in the Clipy repo](https://github.com/clipy-recorder/clipy/issues/new/choose) with the output
of `npx -y @clipy/cli@latest doctor`. Problems with the installers in this repo can go in
[this repo's issues](https://github.com/clipy-recorder/claude-code-screen-recorder/issues).
