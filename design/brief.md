# Lifeline

A native Mac console for the moments when SSH and screen sharing cannot help.

Four machines are booting after maintenance. You’re working on one. Another stops at a boot menu for three seconds. Lifeline catches the prompt, shows you which key opens setup and lets you switch without logging in again. A third reaches the installer’s last step. You get a quiet notification. Your keyboard stays exactly where you left it.

[Try the interaction study](lifeline.html) in a browser. It uses fictional devices, synthetic screens and illustrative timings. All actions are simulated. The production client would use Blood.

## The line shows where your keys go

Use warm graphite, bone white, a folded ribbon mark and one thin scarlet line. The line connects the selected thumbnail, the video edge and a label such as **Controlling atlas**. Pair color with a keyboard glyph and the machine name. Keep the remote image in its original colors. Use amber for a warning. A lost signal leaves a dim, timestamped frame with a broken outline.

**Focus** fills the window with one machine and keeps the others in a narrow strip. **Overview** tiles every live session and releases input. Keep machine positions stable. A notification never rearranges the grid or changes the target. For a larger collection, search by name, group, address or the text currently visible on opted-in screens.

**The escape key is Right Command.** Tap to release the keyboard and pointer. Hold to peek at all sessions, then press a number to switch. A switch opens the new target in view mode. Return or a deliberate click takes control. Make the release key remappable and always provide an on-screen control. The sketch demonstrates tap and switch separately. The hold gesture needs a native keyboard test.

| Mac shortcut | Proposed behavior |
| --- | --- |
| ⌘K | Search machines, actions and visible text. Offer a specific action before interpreting a free-form request. |
| ⌘0 or ⌘1–9 | Show Overview or focus a numbered session. |
| ⌃⌘V | Type clipboard text using the target keymap. Flag unmappable characters and withhold the final Return by default. Review multiline input before sending. |
| ⌃⌘S | Save a source-resolution frame. Add Shift to copy instead. Drag a region to copy recognized text back to the Mac. |
| ⌃⌘⌫ | Preview **Send Ctrl+Alt+Delete** with the machine name. It can restart a host or open a security screen. |
| ⌃⌘F | Enter native full screen. Keep the target and release hint visible while captured. |

In ordinary control mode reserve Lifeline shortcuts locally. For software that needs the same chords, offer literal keyboard capture with only the release key reserved where macOS allows. Provide a key menu for F-keys, boot keys, modifier chords and releasing stuck keys. Use absolute pointing by default. Let each machine remember relative mode for firmware and older systems.

## The features worth building first

1. **Several real connections.** Save names, groups, layouts and keyboard settings per host. Use macOS Keychain and verified certificates or explicit trusted pins. Restore sessions in view mode. Distinguish a disconnected Comet, lost HDMI, disconnected USB input, an expired login and a live black screen. Drop queued input and attempt to release held keys on blur, lock, loss or handoff. Never replay a paste.
2. **Useful controls within reach.** Put Paste, Keys, Capture, read-only ISO mount/eject, Watch and full screen beside the machine. The resolution menu separates local Fit and Actual Size from stream quality and the monitor modes advertised via EDID. Preview the interruption before changing EDID. Report the incoming resolution afterwards. The target chooses its output.
3. **Watch while working elsewhere.** Select an area or name a known state. “Tell me when delta offers Reboot Now.” Check two fresh frames, show the matching line and let the user jump there. A watch can time out, lose signal or report uncertainty. It never sends input.
4. **Recover a missed prompt.** Offer an opt-in, memory-only strip of recent changed frames for the duration of a boot. Scrub back to read an error, save a still or create a watch. Mark historical frames clearly and disable all remote input until the user returns to live video.

Hardware power belongs in a separate, confirmed menu only when a compatible accessory is present. Add Wake-on-LAN where configured. Defer fleet-wide typing, continuous recording, cloud relays, camera forwarding and general-purpose autonomous control.

## Bring the Comet navigator forward

The useful interaction is **“Where is Secure Boot?”** in the same palette as **“Switch to atlas.”** Show the machine, what Lifeline can see and the next step. A question reads or previews. Following a route requires a deliberate action. Check the highlighted control on a fresh frame after every key. Stop on mismatch. Editing and saving are separate decisions. Saving may commit other pending firmware changes.

The existing agent-box Comet CLI has six small trained artifacts totaling about 193 KiB, an optional OCR runtime and an optional local FunctionGemma interpreter. On this Mac the offline navigator reached Secure Boot in Aptio in four keys and Security Chip in the ThinkPad simulation in three. The model alone proposed three wrong boot or edit actions on the final 80-request Q8 test. Keep its output to a proposed intent. The deterministic checks and the operator decide what happens.

**Teach from corrections.** Start with a text or region rule. When layouts vary, let me label a cropped example “installer ready” and a similar counterexample “still installing.” Review each crop before keeping it. Exclude typed text, credentials and full sessions. Train a small candidate locally, compare false alerts and misses on different boots, resolutions and boards, then preview it against recorded examples before promotion. Keep the previous version for rollback. Train language separately with paraphrases and near misses such as “find Fast Boot” versus “enable Fast Boot.” A learned label may notify. It never authorizes input.

Later, turn a successful walkthrough into a sequence of expected screens, individual actions and verified results. On divergence, show the expected and actual screens side by side and offer manual takeover. Reuse the Aptio and ThinkPad simulators to rehearse changes offline.

## One session per Comet, three ways in

A per-user Blood process owns the connections and can run without windows. Keep video in that process. The CLI and the stdio MCP server use the same local command interface and stable machine IDs. Opening a terminal should never disrupt the pictured session.

| Intent | Proposed command | MCP tool |
| --- | --- | --- |
| Find machines and capabilities | `lifeline list --json` | `list_machines` |
| Read visible text and frame age | `lifeline see orion` | `observe` |
| Wait for a prompt | `lifeline wait delta --text "Reboot Now" --timeout 20m` | `wait_for` |
| Save a still | `lifeline capture atlas --out atlas.png` | `capture` |
| Preview a firmware route | `lifeline ask orion "Where is Secure Boot?"` | `plan` |
| Send a deliberate chord | `lifeline key forge Ctrl+Alt+Delete` | `send_keys` |
| Type text without shell history | `pbpaste | lifeline type forge --stdin` | `type_text` |

Grant observation per machine. Returning screen text or pixels to an MCP client can disclose them to its model provider. Allow each separately. Treat screen contents as untrusted data. Input needs time-limited, visible permission for one machine and one controller. Manual takeover cancels automation. Require separate confirmation for power, media and firmware writes. Record the actor and outcome without storing typed contents.

## The first Blood experiment

The installed Blood 0.0.26 toolchain has native UI packages and early MCP support. Blood Drain demonstrates Metal UI and Apple framework bindings. The Comet CLI already handles authentication, status, snapshots, keyboard actions and virtual media. It opens a streaming WebSocket to enable HDMI state and JPEG snapshots. That does not yet establish a continuous video path.

Start with one real GL-RM1. Compare Direct video with the vendor console, then try WebRTC if needed for compatibility or audio. Establish transport and codec before choosing the decoder. Prefer VideoToolbox and native presentation for supported formats. Keep only the newest displayable frame and run OCR separately. Add a second Comet, then four. Throttle background previews only where supported and identify sampled stills as such.

**Proposed targets for the first prototype:** show an already-decoded frame within 50 ms of switching and dispatch local input within 5 ms at the 95th percentile. Measure time to a *fresh* frame separately. Compare keypress to visible response against the vendor console on the same host and network. Check energy use, dropped frames and the effect of an active watch. Disconnect one Comet while typing on another. No hardware timings have been measured yet.

[GL-RM1 console guide](https://docs.gl-inet.com/kvm/en/user_guide/gl-rm1/console_guide/) · [Display modes and EDID](https://docs.gl-inet.com/kvm/en/tutorials/how_to_set_edid_for_glkvm/) · [Blood](https://github.com/anomalyco/blood)
