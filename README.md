<img src="assets/Lifeline.png" width="92" height="92" alt="Lifeline">

# Lifeline

Lifeline is a native macOS console for GL.iNet Comet KVMs. Keep several machines connected, watch them side by side, and take control of one from the keyboard. The Mac app, command line and stdio MCP server are the same Blood executable.

## Build and open

Use macOS 15 or later, the Xcode command line tools and [Blood](https://github.com/anomalyco/blood). The project pins Blood 0.0.29 and upstream dependencies in the lockfile. With Blood installed, run these commands from the checkout.

```sh
blood toolchain install 0.0.29
export SDKROOT="$(xcrun --sdk macosx --show-sdk-path)"
make check
make app
open Lifeline.app
```

The build produces a locally signed app. It verifies the bundle, its icon and signature, then runs the CLI help command. To use a development signing identity, set `SIGN_IDENTITY` when invoking Make. An ad hoc build can prompt for Keychain access again after rebuilding. This build has no notarization.

**Connect once** opens a temporary connection. **Add a machine** saves the name and address in `~/Library/Application Support/Lifeline/machines.json` and the admin password in macOS Keychain. Saved machines open in view mode on launch. Removing a machine leaves its Keychain entry intact. Search Keychain Access for `dev.dlgh.lifeline` to remove that entry separately.

Use a hostname or `hostname:port` reachable over trusted HTTPS. Lifeline uses the Comet admin login and Direct H.264 stream. The device must support that protocol. There is no certificate bypass, cloud relay, two-step login flow, WebRTC fallback or audio.

## Drive the console

| Shortcut | What happens |
| --- | --- |
| ⌘K | Search machines and commands. Type a setting or watch phrase for more actions. |
| ⌘⇧N / ⌘N | Connect once / add a saved machine. |
| ⌘0 / ⌘1–9 | Show Overview / focus a machine in view mode. |
| Return or click the live picture | Take control. The first click stays local. |
| Right ⌘ | Release input. Hold to peek at Overview. Press a number to switch. |
| ⌃⌘P | Choose a password from 1Password for the focused console. With no sessions open, connect a Comet with 1Password. |
| ⌃⌘V | Review the length and line count before typing the clipboard over USB. |
| ⌃⌘S / ⌃⇧⌘S | Save a PNG in Pictures / copy a live JPEG to the Mac clipboard. |
| ⌃⌘⌫ | Confirm Ctrl+Alt+Delete for the named target. The target decides whether to restart. |
| ⌃⌘F | Toggle native full screen. |

The scarlet border and **Controlling** label show where input goes. Switching sessions, entering Overview, losing focus, stale video and USB loss release input. The **Keys** menu includes function keys, literal chords and relative pointing. Command shortcuts remain local. Paste uses the Comet’s keymap and accepts up to 8,192 bytes of printable ASCII, tabs and line breaks. Interior newlines press Enter. Trailing returns are stripped. Use **Copy screen text** for the opposite direction. It reads visible text using Apple Vision.

**Display** offers Fit and Actual Pixels. The 1080p, 1440p and 4K presets change the monitor description advertised to the target via EDID. That can interrupt video. The target still chooses its output mode. **Media** can mount a complete ISO already on the Comet as a read-only CD or eject a drive. Lifeline refuses to replace mounted media implicitly.

## Use 1Password

Install the optional [1Password CLI](https://developer.1password.com/docs/cli/get-started/) and enable **Settings › Developer › Integrate with 1Password CLI** in the Mac app. Lifeline looks for `op` in the Homebrew and standard macOS CLI locations. It uses the CLI's current account.

**Sign into a Comet** with **Connect with 1Password** on the welcome screen or in ⌘K. Enter the name and HTTPS hostname, select the admin login, then confirm the destination. The session is temporary. Lifeline does not add a Keychain entry or profile for it.

**Type into the remote computer** by focusing its password field, then clicking the key icon beside Paste or pressing ⌃⌘P. Search by item or vault, select a login and check the machine name and address before confirming. The password travels through the Comet as USB keystrokes. Lifeline leaves the Mac clipboard alone and never submits the form. It cannot verify which remote field has focus. Check the target keyboard layout, especially for punctuation. USB passwords must contain only printable ASCII. Escape cancels the lookup.

The picker requests metadata for Login, Password and Server items. It asks `op read` for the selected item's standard password field using vault and item IDs. Lifeline does not expose vault browsing or password retrieval through MCP.

## Watch a boot

Choose **Watch for text** and enter a phrase such as `Reboot Now`. Two consecutive matching snapshots trigger an in-app message and a request for Dock attention. A watch never sends keys. **Keep recent frames in memory** samples up to 15 stills. Use **Review recent frames**, step with the arrow keys, save a frame with ⌃⌘S, then press Escape to return to live video.

**Teach a watch** accepts a label, a matching line and a counterexample. It stores only the normalized examples in a local `watch-<label>.json` file. Use `@label` to match similar OCR lines against the examples. Avoid putting private text in training data. This trains a local example classifier. It does not fine-tune a language model.

The firmware navigator includes adapted Blood code and trained weights from the agent-box Comet project. Lifeline has no runtime or build dependency on that checkout or its CLI. It recognizes supported English keyboard-driven menus, estimates focus and suggests a next step. **Interpret a firmware request** previews an intent offline. **Find a firmware setting** reads the current screen. **Navigate to a setting** requires confirmation and can send menu keys. It rechecks the selection and stops on an unexpected screen. Recognition can be wrong. Keep the console visible. There is no automatic edit or save action.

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
