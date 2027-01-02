<h1 align="center">
  <img src="assets/Lifeline.png" width="96" height="96" alt=""><br>
  Lifeline
</h1>

<p align="center"><strong>Watch and control multiple GL.iNet Comet KVMs on Mac, iPad and iPhone.</strong></p>

<p align="center">
  <a href="#build-and-open">Mac setup</a> ·
  <a href="#ipad-and-iphone">iPad and iPhone</a> ·
  <a href="#drive-the-console">Controls</a> ·
  <a href="#use-1password">1Password</a> ·
  <a href="#watch-a-boot">Watches</a> ·
  <a href="#find-a-firmware-setting">Firmware</a> ·
  <a href="#command-line">CLI</a> ·
  <a href="#mcp-server">MCP</a>
</p>

![Lifeline controlling the atlas login screen, with three other connected consoles in the sidebar](assets/screenshots/focus.png)

*All screenshots show sample sessions with fictional machines and logins.*

## Why Lifeline?

You reboot a server and SSH never comes back. Is it waiting for a disk passphrase? Did it boot into the installer again?

Lifeline connects directly to each Comet. You see the server’s HDMI output and control its keyboard and mouse over USB, even before the operating system starts. Only the Comet needs to be reachable over the network. There’s nothing to install on the server.

- **Watch several machines at once.** See live consoles [side by side](#drive-the-console), then jump to one with ⌘1–9. The scarlet border shows which machine gets your keystrokes.
- **Reinstall a server from your Mac.** Mount an ISO from the Comet, send boot keys or Ctrl+Alt+Delete, adjust display settings and save screenshots.
- **Skip the retyping.** Paste commands over USB, type a password from [1Password](#use-1password) without putting it on the clipboard, or copy an error message back using Apple Vision.
- **Get notified when an installer finishes.** [Watch for `Reboot Now`](#watch-a-boot) while you work on another machine. Teach Lifeline to recognize similar prompts or step back through recent frames to read a missed message.
- **[Find firmware settings](#find-a-firmware-setting).** Ask “Where is Secure Boot?” and a local model suggests the next menu move on supported firmware without sending any keys.
- **Automate console checks.** Use the [CLI](#command-line) to wait for a login prompt or give an agent [MCP access](#mcp-server) to specific machines. An agent needs separate permission to send keys.

## iPad and iPhone

Lifeline for iOS is a separate app written entirely in [Blood](https://github.com/anomalyco/blood). The [touch interface](ios/src) calls UIKit directly. Both apps use the same [Blood sources](src) for Comet sessions, H.264 playback, USB input, profiles, media, display presets, text recognition, watches and firmware guidance.

Install Blood 0.0.29 and Xcode 26 on an Apple silicon Mac. Open [the Xcode project](ios/Lifeline.xcodeproj), select **Lifeline** and choose an iPad or iPhone running iPadOS or iOS 18 or later. To install on a physical device, choose your development team under **Signing & Capabilities**. Xcode runs [the Blood build script](ios/build.sh), links the app and signs it. Regenerate the project with `xcodegen generate --spec ios/project.yml` after changing the project structure.

Enter a machine name, the Comet hostname or IPv4 address with an optional port, and its admin password. The Comet needs trusted HTTPS and Direct H.264. Leave **Save login in Keychain** on to reconnect in view mode, or turn it off for a temporary session. Saved logins stay on this device. Removing a machine deletes its saved login. Password fields support iOS AutoFill, including 1Password when enabled.

<p align="center">
  <img src="assets/screenshots/ipad.png" height="560" alt="Lifeline on iPad with the active console above a trackpad and three live previews">
  <img src="assets/screenshots/iphone.png" height="560" alt="Lifeline on iPhone with a compact toolbar and scrolling live previews">
</p>

- **Switch machines.** Overview shows live consoles. Wide iPad windows put other machines in a collapsible sidebar beside the picture. Tall windows put them below it. Hold and drag a preview in Overview or the strip to reorder machines. Use ⌘0 for Overview, ⌘1–9 to switch, ⌘B to hide or show the sidebar, ⌘K to search and ⌘N to add a machine.
- **Take control.** The first tap stays local. Tap again to click, drag with one finger, or hold to right-click. Pinch to zoom and pan with two fingers. In portrait, use the separate trackpad to point without covering the picture. Tap **Release** or press right ⌘ to stop sending input.
- **Send keys.** Use a hardware keyboard or the US software keyboard. **Keys** has boot keys and custom shortcuts. **Paste** lets you review text and the number of Return presses. The machine menu also offers **Type password**.
- **Read and watch.** **Capture** copies a snapshot or reads its text locally with Apple Vision. **Watch** checks two consecutive snapshots for text or a learned label. It can keep up to 15 recent frames in memory. Backgrounding the app disconnects streams and clears recent frames. Watches resume with the app.
- **Manage the Comet.** Open **Device** to check status, mount an existing read-only ISO, eject it or change the advertised display mode. Choose **Find a firmware setting** in the machine menu to ask the local model for the next key to press.

Automated firmware navigation, the 1Password CLI picker, command-line tools and MCP are Mac features. The sections below describe the Mac app.

## Build and open

The Mac app, command line and Model Context Protocol (MCP) server share one [Blood](https://github.com/anomalyco/blood) executable. The project pins Blood 0.0.29 and locks its dependencies. Install Blood and the Xcode command line tools on macOS 15 or later, then run these commands from the checkout.

```sh
blood toolchain install 0.0.29
export SDKROOT="$(xcrun --sdk macosx --show-sdk-path)"
make check
make app
open Lifeline.app
```

The checks run the shared and Mac tests, then typecheck and lint both source sets. The Mac build produces a locally signed app. It verifies the bundle, its icon and signature, then runs the CLI help command. To use a development signing identity, set `SIGN_IDENTITY` when invoking Make. An ad hoc build can prompt for Keychain access again after rebuilding. This build has no notarization.

For a temporary session, choose **Connect once**. Give the machine a name and enter the Comet’s hostname and admin password. Once you see live video, press Return to take control. Press the right ⌘ key to release it.

**Add a machine** saves the name and address in `~/Library/Application Support/Lifeline/machines.json` and the admin password in macOS Keychain. Saved machines open in view mode on launch. Removing a machine leaves its Keychain entry intact. Search Keychain Access for `dev.dlgh.lifeline` to remove that entry separately.

Use a hostname or `hostname:port` reachable over trusted HTTPS. Lifeline uses the Comet admin login and Direct H.264 stream. The device must support that protocol. There is no certificate bypass, cloud relay, two-step login flow, WebRTC fallback or audio.

## Drive the console

Press ⌘0 for Overview, which shows up to nine consoles at a time. From a focused console, hold the right ⌘ key to peek at Overview and press a number to switch machines. Drag a machine in Overview or the Sessions sidebar to reorder sessions; saved machines keep their new order. Each session stays connected.

![Overview with a lock screen, a Linux terminal, a UEFI setup menu and an Ubuntu Server installation side by side](assets/screenshots/overview.png)

| Shortcut | What happens |
| --- | --- |
| ⌘K | Search machines and commands. Type a setting or watch phrase for more actions. |
| ⌘⇧N / ⌘N | Connect once / add a saved machine. |
| ⌘0 / ⌘1–9 | Show Overview / focus a machine in view mode. |
| ⌘B / ⌥⌘S | Hide or show the Sessions sidebar in Focus. |
| Return or click the live picture | Take control. The first click stays local. |
| Right ⌘ | Release input. Hold to peek at Overview. Press a number to switch. |
| ⌃⌘P | Choose a password from 1Password for the focused console. With no sessions open, connect a Comet with 1Password. |
| ⌃⌘V | Review the length and line count before typing the clipboard over USB. |
| ⌃⌘S / ⌃⇧⌘S | Save a PNG in Pictures / copy a live JPEG to the Mac clipboard. |
| ⌃⌘⌫ | Confirm Ctrl+Alt+Delete for the named target. The target decides whether to restart. |
| ⌃⌘F | Toggle native full screen. |

The scarlet border and **Controlling** label show where input goes. You keep control until you press right ⌘, switch sessions, enter Overview or run a command. Input pauses while Lifeline is in the background or the picture or USB drops out, then resumes by itself. Pausing releases held keys and nothing is replayed. The click that brings Lifeline forward stays local. While you hold control, CLI and MCP input and device changes for that machine are refused. The **Keys** menu includes function keys, literal chords and relative pointing. Command shortcuts remain local. Paste uses the Comet’s keymap and accepts up to 8,192 bytes of printable ASCII, tabs and line breaks. Interior newlines press Enter. Trailing returns are stripped. Use **Copy screen text** for the opposite direction. It reads visible text using Apple Vision.

**Display** offers Fit and Actual Pixels. The 1080p, 1440p and 4K presets change the monitor description advertised to the target via EDID. That can interrupt video. The target still chooses its output mode. **Media** can mount a complete ISO already on the Comet as a read-only CD or eject a drive. Lifeline refuses to replace mounted media implicitly.

## Use 1Password

Install the optional [1Password CLI](https://developer.1password.com/docs/cli/get-started/) and enable **Settings › Developer › Integrate with 1Password CLI** in the Mac app. Lifeline looks for `op` in the Homebrew and standard macOS CLI locations. It uses the CLI's current account.

<p align="center">
  <img src="assets/screenshots/1password.png" width="538" alt="Lifeline’s 1Password picker lists login names and vaults and identifies atlas as the destination">
</p>

**Sign into a Comet** with **Connect with 1Password** on the welcome screen or in ⌘K. Enter the name and HTTPS hostname, select the admin login, then confirm the destination. The session is temporary. Lifeline does not add a Keychain entry or profile for it.

**Type into the remote computer** by focusing its password field, then clicking the key icon beside Paste or pressing ⌃⌘P. Search by item or vault, select a login and check the machine name and address before confirming. The password travels through the Comet as USB keystrokes. Lifeline leaves the Mac clipboard alone and never submits the form. It cannot verify which remote field has focus. Check the target keyboard layout, especially for punctuation. USB passwords must contain only printable ASCII. Escape cancels the lookup.

The picker requests metadata for Login, Password and Server items. It asks `op read` for the selected item's standard password field using vault and item IDs. Lifeline does not expose vault browsing or password retrieval through MCP.

## Watch a boot

When an Ubuntu installation starts, choose **Watch** and select **Notify when installer offers Reboot Now**. Switch to another console. When Lifeline sees the prompt in two consecutive snapshots, it shows a message and requests attention in the Dock. A watch never sends keys.

<p align="center">
  <img src="assets/screenshots/watch.png" width="538" alt="The Watch menu with the Reboot Now notification selected above options to teach a watch or review recent frames">
</p>

For other prompts, choose **Watch for text** and enter a phrase. To catch messages that disappear quickly, turn on **Keep recent frames in memory**. Lifeline keeps up to 15 stills. Choose **Review recent frames**, step with the arrow keys, save a frame with ⌃⌘S, then press Escape to return to live video.

If the wording varies, choose **Teach a watch**. Give it a label such as `ready`, a matching line such as `Installation complete` and a counterexample such as `Installation in progress`. Enter `@ready` in **Watch for text** to match similar lines on screen. Lifeline compares the text locally and stores only the normalized examples in `watch-<label>.json`. Keep private text out of those examples.

## Find a firmware setting

With the firmware menu visible, press ⌘K and choose **Find a firmware setting**. Enter `Secure Boot`. Lifeline reads the current screen, estimates which item is selected and suggests the next step. To try a request such as `enable virtualization` without connecting to a machine, choose **Interpret a firmware request**.

**Navigate to a setting** asks for confirmation before sending menu keys. Lifeline checks the selection after each step and stops if the screen changes unexpectedly. It never edits or saves a setting automatically. Keep the console visible because recognition can be wrong.

The local models support English firmware menus operated with a keyboard. Lifeline includes adapted Blood code and trained weights from the agent-box Comet project. It builds and runs independently of that project and its CLI.

## Command line

Use the signed app’s executable for consistent Keychain access. The examples below use a fictional machine.

```sh
ll="$PWD/Lifeline.app/Contents/MacOS/lifeline"
"$ll" --help
"$ll" add lab lab-kvm.example.org
"$ll" list
"$ll" status lab
"$ll" capture lab --out console.png
"$ll" see lab
"$ll" ask lab "Where is Secure Boot?"
"$ll" inspect console.png "Where is Secure Boot?"
"$ll" interpret "enable virtualization"
"$ll" teach ready yes "Installation complete"
"$ll" teach ready no "Installation in progress"
"$ll" wait lab --text @ready --timeout 20m
```

For a temporary session, pass a hostname and a private file descriptor containing one password line. A password is never needed on the command line.

```sh
"$ll" probe lab-kvm.example.org --password-fd 3 3<"$PRIVATE_PASSWORD_FILE"
"$ll" status lab-kvm.example.org --op-login 'op://Lab/Comet admin/password'
```

The following commands **send input or change the device**. Use only on the intended machine.

```sh
pbpaste | "$ll" type lab --stdin
"$ll" key lab Ctrl+Alt+Delete
"$ll" navigate lab "Secure Boot" --confirm
"$ll" resolution lab 1920x1080 --confirm
"$ll" mount lab rescue.iso
"$ll" eject lab
```

## MCP server

Start the executable with `mcp` over standard input and output. It exposes no machines by default. Replace the example absolute path and profile name in your client's configuration.

```json
{
  "mcpServers": {
    "lifeline": {
      "command": "/Applications/Lifeline.app/Contents/MacOS/lifeline",
      "args": ["mcp", "--allow", "lab"]
    }
  }
}
```

- Repeat `--allow NAME` for saved machines. For an inherited private password descriptor, use `--temporary NAME HOST FD` instead.
- Read access includes `list_machines`, `status`, `observe`, `plan` and `wait_for`. MCP waits last up to 30 seconds. Text extracted locally can be sent by the client to its model provider. Treat remote text as untrusted.
- `--pixels` adds `capture` for the allowed hosts and sends JPEGs to the client. A capture cannot specify a local output path.
- `--input NAME` also grants observation and allows `send_keys` and `type_text` for that one machine for five minutes after server startup. An authorized chord can restart the machine. Stop the server to revoke access early. No media, EDID or firmware-navigation tools are exposed.

## Implementation and verification

Each GUI connection has a worker for TLS, control and video WebSockets. The app turns Annex B packets into Core Media samples and presents them with AVFoundation. Network actions and Vision run off the main thread. The footer shows media heartbeat round-trip time and submitted video samples per second. It does not measure keyboard latency. CLI and MCP calls currently open their own short-lived sessions. Local advisory locks serialize input and device changes by hostname and port across Lifeline processes. Other KVM clients and alternative hostnames are outside that lock.

`make check` checks, tests and lints the project. `make verify` validates the built app. For a read-only smoke test of two real streams, use the app executable and temporary login descriptors.

```sh
"$ll" verify first.example.org second.example.org 3<"$FIRST_PASSWORD_FILE" 4<"$SECOND_PASSWORD_FILE"
```

This runs the native window for nine seconds, exercises local shortcuts in view mode, prints stream statistics, and disconnects. The separate `probe` command checks decoding, status, snapshot conversion and local OCR without printing screen contents. The [original design brief](design/brief.md) and [interaction study](design/lifeline.html) include ideas beyond this first build.
