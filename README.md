# F4 GT Toolkit

A root-powered control app for the Xiaomi/Redmi **POCO F4 GT** (codename
`ingres`) that gives you back two things MIUI/HyperOS keep locked behind
their own apps: the back RGB notification LED, and the two pop-up shoulder
triggers. No system-app privileges, no custom ROM, no rebuilding the
kernel — just root and a couple of small shell daemons talking directly to
the same drivers the stock firmware uses.

This README is the technical write-up: what the app actually does to the
hardware, why it's built the way it is, and the handful of driver quirks
that took real trial-and-error (and a fair amount of `adb shell` archaeology)
to pin down. If you just want to install it, grab the latest APK from
Releases and skip to [Building & installing](#building--installing).




<img width="540" height="1200" alt="Screenshot_20260820-160931_F4 GT Toolkit" src="https://github.com/user-attachments/assets/df7c6f85-5587-467e-aa63-0dca5c6c6bc2" />
<img width="540" height="1200" alt="Screenshot_20260820-160915_F4 GT Toolkit (1)" src="https://github.com/user-attachments/assets/33813f33-2f7f-460f-bc8a-fe53fa57f9db" />
<img width="540" height="1200" alt="Screenshot_20260820-160915_F4 GT Toolkit" src="https://github.com/user-attachments/assets/b8d556f0-700f-4240-acc2-95412ca44c8a" />
<img width="540" height="1200" alt="Screenshot_20260820-160911_F4 GT Toolkit" src="https://github.com/user-attachments/assets/07a692a1-7444-4e38-b9e7-eaea7b47f61f" />
<img width="540" height="1200" alt="Screenshot_20260820-160900_F4 GT Toolkit" src="https://github.com/user-attachments/assets/aeda60bc-a96c-400b-87d9-6537eb22349a" />
<img width="540" height="1200" alt="Screenshot_20260820-160856_F4 GT Toolkit (1)" src="https://github.com/user-attachments/assets/e382240f-1884-4363-b7e3-4e7266edbec0" />
<img width="540" height="1200" alt="Screenshot_20260820-160856_F4 GT Toolkit" src="https://github.com/user-attachments/assets/59de308f-397f-4ed3-adaa-e790e6bd4a36" />
<img width="540" height="1200" alt="final1" src="https://github.com/user-attachments/assets/f21152cc-dbf4-49e2-9790-2f2ddb88a51b" />

---

## 1. What this is, and what it needs

### Features

**LED**
- Drives the `aw22xxx_led` kernel driver directly over sysfs — no HAL, no
  vendor service, no Magisk module required at runtime.
- Reacts automatically to three states: full charge, charging (in
  progress), low battery, and unread notifications — each independently
  enabled, each with its own colour/brightness/effect.
- 19 built-in firmware effects (solid, breathe, collision, skyline,
  flower, two audio-reactive patterns, and a dozen fixed presets), plus
  fully custom RGB + brightness for any of the four trigger states.
- Adjustable max drive current (2–20 mA) and breathing pulse speed.
- A live 3D chip visualisation in the app so you can preview a colour
  before committing it to the daemon.
- Runs as a background poll loop (default every 2s) so the light keeps
  reacting even with the app closed, and can restart itself after reboot.

**Triggers**
- Maps the two shoulder buttons to on-screen taps, for games that have no
  idea POCO-specific hardware triggers exist.
- **Direct mode**: the touch goes down the instant you press, and up the
  instant you release — for games where "held" state matters (aiming,
  fire-select wheels).
- **Gestures mode**: splits one button into tap / long-press / double-press,
  each independently bound to a tap, a system action (lock, volume,
  back/home/recents, screenshot), or launching an app.
- A phone-shaped on-screen diagram shows which physical edge each trigger
  corresponds to, since "left"/"right" only makes sense once you know
  which way you're holding the phone.

### Requirements — read this before opening an issue

This is **not** a generic Android app. It talks to two pieces of hardware
by their exact sysfs/evdev paths, hardcoded, because those paths are not
discoverable in any generic way. Concretely, it needs:

- **A POCO F4 GT (`ingres`) specifically**, or another device shipping the
  *exact same* `aw22xxx_led` LED driver and `xm_gamekey` trigger input
  driver already built into the kernel — this app does not ship, flash, or
  otherwise install either driver. If `/sys/class/leds/aw22xxx_led` and an
  input device named `xm_gamekey` don't already exist on your phone, this
  app has nothing to attach to and every feature will silently fail to do
  anything (the daemons check for both at startup and report an error
  status rather than crash, but they can't conjure hardware support that
  isn't there).
- **AOSP-based Android** with a working `su` binary — tested against
  HyperOS on this specific device, rooted via **KernelSU** (also works with
  Magisk; the app just shells out to whatever `su` resolves to). The
  bundled boot receiver and daemons assume a fairly standard `/system/bin`
  toolset (`sh`, `awk`, `getevent`, `sendevent`, `dumpsys`) — present on
  every AOSP derivative, but worth mentioning if you're on something more
  exotic.
- **Root granted to this specific app.** Every privileged operation, from
  reading `/sys/class/power_supply/battery/status` to writing the LED's
  `rgb` register, goes through `su -c`. There is no non-root mode.

If those boxes are ticked, the rest of this document explains exactly what
happens under the hood.

---

## 2. Architecture, in one paragraph

There's no native Android service, no JNI, no HAL implementation. The
Flutter app's only job is to *generate a small POSIX shell script*
(one for the LED, one for the trigger watcher), base64-encode it, and hand
it to `su -c "echo <b64> | base64 -d | sh"`, which decodes and runs it as a
detached background process (`nohup ... &`) under `/data/local/tmp`. That
script polls or watches the hardware in a loop, writes a one-line status
heartbeat to a file, and the app polls *that* file to show live state in
the UI. Stopping a daemon means killing the PID recorded in a pidfile.
Surviving a reboot means a `BOOT_COMPLETED` receiver replaying the exact
same script if an "enabled" marker file is present. That's the entire
runtime model — two shell loops and a handful of flat files under
`/data/local/tmp/f4gt_led` and `/data/local/tmp/f4gt_triggers`.

The advantage of this approach over a "real" background service: it needs
zero special Android permissions beyond root, survives Doze/App Standby
without any battery-optimisation exemption dance (the process isn't
attached to the app at all once launched), and is trivially inspectable —
`cat /data/local/tmp/f4gt_led/daemon.sh` shows you *exactly* what's
running, in a language anyone can read.

---

## 3. The LED subsystem

### The chip and its sysfs interface

The back LED is driven by an **Awinic AW22xxx** RGB LED controller, exposed
by the `aw22xxx_led` kernel driver at:

```
/sys/class/leds/aw22xxx_led/
├── hwen         # 0/1 — hardware enable. Toggling 0→1 is a full chip
│                #        reset: every register (including imax) reverts
│                #        to its power-on default.
├── imax         # 0-7 — max drive current index (see table below).
│                #        Anything >7 is clamped back to 7 by the driver.
├── effect       # 0-18 — which firmware .bin pattern to load.
├── cfg          # 1 or 2 — see "The cfg=1 vs cfg=2 trap" below.
├── rgb          # "<slot 0-8> <6 hex chars>" — per-slot colour table.
├── frq          # 0-4032 — breathing rise/hold/fall/off time, ms.
└── brightness   # 0-255 — global brightness. >0 forces task0 to a
                 #          built-in pattern unconditionally (see below).
```

None of this is documented anywhere public — it's reconstructed from the
actual kernel driver source
(`Ingres-Centre/android_kernel_xiaomi_sm8450`,
`drivers/leds/leds-aw22xxx.c`) and the real firmware blobs shipped in
`Ingres-Centre/proprietary_vendor_xiaomi_ingres`
(`aw22xxx_cfg_*.bin`), not guessed from behaviour.

### The `cfg=1` vs `cfg=2` trap

This is the single most important thing to understand about this chip, and
the thing that broke every early attempt at "just set a colour": **there is
no register for "show this arbitrary 24-bit colour right now."** The MCU on
the chip only knows how to play back firmware-baked animation programs. The
`rgb` sysfs table exists purely as a *substitution* table that some — not
all — of those programs read from when they're loaded:

- `cfg = 1` tells the driver to replay an effect's `.bin` bytes **verbatim**,
  ignoring `rgb`/`frq` completely.
- `cfg = 2` (or anything other than 1) tells the driver to substitute the
  `rgb`/`frq` values into specific byte offsets *before* loading the effect.

Whether that substitution actually changes anything depends entirely on
whether the specific effect's `.bin` file has real data at those offsets —
which we only know by having parsed the actual files:

| Effect | Reads `rgb`? | Reads `frq`? | Notes |
|---|---|---|---|
| 1 · Solid | ✅ | — | Baked colour is white; useless without `cfg=2` + seeded `rgb` |
| 2 · Breathe | ✅ | ✅ | The *only* effect with real `frq` bytes |
| 3 · Collision | ✅ | — | Baked **fully black** — invisible without a custom colour |
| 4 · Skyline | ✅ | — | Same — baked black |
| 5 · Flower | ✅ | — | Same — baked black |
| 6/7 · Music (audio-reactive) | ❌ | — | Fixed colour, no-op to recolour |
| 8–18 · fixed presets | ❌ | — | Already bake their own real colour — `rgb` must be left alone |

So "custom colour" mode (used for charging, and optionally for full/notif/
low-battery) doesn't touch `effect` selection logic at all: it seeds all 9
`rgb` slots with the scaled colour, loads effect 1, and sets `cfg=2`. Colour
picking a *named* effect, meanwhile, only seeds `rgb` first if that effect
is one of the five that actually reads it — otherwise it's `cfg=1`,
untouched playback.

An earlier version of this app wrote directly to `task0`/`task1` (raw
on-chip animation-program slot indices) trying to set colour — that
appeared to sort-of work, then silently got overwritten by the very next
`brightness > 0` write, because `aw22xxx_brightness_work()` in the driver
unconditionally forces `task0` back to a fixed built-in pattern whenever
brightness changes. That's why brightness and colour application are
always issued together in the same block, never independently.

### The other landmine: byte order

The `rgb` register is documented (by naming convention alone — there's no
real datasheet available) as taking R,G,B. It does not. Empirically, and
confirmed by the exact symptom (moving the **R** slider changed **blue**,
**G** changed **red**, **B** changed **green** — a clean channel rotation,
not a random swap), the chip's actual slot order is **B, R, G**. Every
colour write in this app packs the hex string as `printf '%02x%02x%02x' B R
G`, not `R G B`. If you're reading the shell scripts and this looks
backwards, it isn't — it's compensating for the hardware.

### Current limiting

`imax` selects a current index, not raw milliamps:

| Index | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
|---|---|---|---|---|---|---|---|---|
| mA | 2 | 3 | 4 | 6 | 9 | 10 | 15 | 20 |

The chip boots at index 0 (2 mA — barely visible) until something writes
`imax`, and the driver hard-clamps any write above 7 straight back down to
7 (`AW22XXX_IMAX_LIMIT` in the kernel source), so 7/20 mA is both the
default and the practical ceiling reachable through this driver.

### The daemon loop

`LedScriptBuilder` bakes a `LedProfile` (every user-tunable knob — enabled
flags, per-state effect/colour/brightness, threshold, poll interval,
current limit, pulse speed) into one self-contained shell script. The loop
itself is short: read `/sys/class/power_supply/battery/{status,capacity}`,
grep `dumpsys power` for wakefulness, count active notifications via
`dumpsys notification`, decide a target state (`off` / `full` / `charging`
/ `lowbatt` / `notif`, in that priority order), and — only on an actual
state *change*, not every tick — replay the `hwen` reset + `imax` +
colour/effect + `cfg` sequence for that state. Every tick also writes a
heartbeat line (`TS=… BATT=… CAP=… CNT=… SCR=… TARGET=…`) to a status file
the app polls, so the UI reflects reality without the daemon needing to
talk back to the app directly.

An optional "performance tweaks" toggle additionally nudges the I/O
scheduler to `mq-deadline`, disables a few per-queue accounting knobs, and
lowers the cached-process limit — cosmetic quality-of-life tweaks carried
over from the community Magisk module this app's LED half is spiritually a
rewrite of, unrelated to the LED hardware itself.

---

## 4. The trigger subsystem

### Why this exists instead of using the real thing

The F4 GT's two pop-up shoulder buttons are real hardware, reported by a
kernel input device named **`xm_gamekey`** as plain `KEY_F1`/`KEY_F2`
press/release events (see `gamekeys/xm_gamekeys.c` and the stock
`gamekeyd` daemon's `daemon/src/gamekey/mod.rs`, both in
`Ingres-Centre/android_kernel_xiaomi_sm8450-modules` and
`android_vendor_xiaomi_gamekey`). There's already a first-party daemon that
turns these into game-macro taps, exposed through a VINTF binder HAL
(`org.ingres.gamekeys.ISettingsService`) — but that interface only grants
call permission to the privileged `gamekeys_app` SELinux domain. A normal
app, rooted or not, can't reach it without patching SELinux policy, which
is a much bigger ask than "grant root." So this app reimplements the same
idea from scratch: a root shell daemon reads `xm_gamekey` directly with
`getevent`, no binder and no policy changes involved — just the same root
access the LED daemon already needs.

(One naming note if you go reading the kernel/daemon source: it calls the
two triggers "upper"/"lower", their physical order along the top edge in
portrait orientation. Held in a landscape gaming grip, "upper" is on your
right hand and "lower" is on your left — this app labels them "left
trigger"/"right trigger" to match how you'd actually describe them while
playing, not the kernel's portrait-relative naming.)

### Turning a button press into a touch

`TriggerScriptBuilder` generates a daemon that pipes `getevent -l
$xm_gamekey_device` into a `while read` loop, pattern-matching lines for
`KEY_F1`/`KEY_F2` DOWN/UP. What happens next depends on mode:

- **Direct**: DOWN fires `input motionevent DOWN x y` immediately, UP fires
  `input motionevent UP x y` at the same point — a real, sustained touch
  for exactly as long as the button is held.
- **Gestures**: classification can only happen on release, since a tap and
  the first half of a double-press look identical until then. On UP, the
  daemon measures press duration against a long-press threshold (450ms
  default); a short press starts a timer (280ms) waiting for a *second*
  press before committing to "tap" — if one arrives in time, it fires
  "double-press" instead. This trades a little latency on plain taps for
  the ability to distinguish three gestures from one button.

All synthetic touches — direct or gestures, tap or system action — go
through Android's own **`input`** command (`input tap`, `input motionevent
DOWN/UP`), not a raw kernel-level input injection. That's a deliberate,
hard-won choice: see the note below.

### A dead end worth documenting: raw `sendevent` injection doesn't work here

An earlier iteration of the trigger-macro feature (record an arbitrary
tap/swipe sequence via `getevent`, replay it verbatim via `sendevent`
straight to the touchscreen's kernel device) turned out to be fundamentally
unreliable on this ROM, and it's worth writing down why, since it cost a
lot of on-device debugging to actually nail down:

- The real touchscreen driver, `fts`, sits at some `/dev/input/eventN` —
  but so does a second device literally named **`touch-injector`**, with
  *byte-for-byte identical* capabilities and coordinate ranges. It's
  almost certainly part of the OEM's own built-in gaming-macro tooling.
- Android's `InputReader` holds an exclusive `EVIOCGRAB` on the real `fts`
  node, so nothing else — root or not — can *read* it. `touch-injector`
  exists specifically as a readable mirror for recording.
- But writing synthetic events via `sendevent` to *either* device — `fts`
  directly, or the mirror — does not reliably produce a real, Android-
  recognised touch. Confirmed by replaying a byte-exact capture of a real
  physical tap back through `sendevent`: nothing happens, on either
  device, even though the identical raw bytes were what got captured in
  the first place. The mirror channel itself is also flaky under
  synthetic bursts — sometimes captures everything, sometimes nothing,
  sometimes drops individual fields — which points at this being
  deliberate anti-macro/anti-cheat hardening in the ROM's input stack, not
  a bug in this app's shell scripts.
- Android's own `input` command (`input tap`, `input motionevent`),
  by contrast, injects at the framework level and works every time,
  reliably — which is exactly why every touch this app generates, for both
  Direct and Gestures trigger modes, goes through it instead of raw evdev
  writes.

The practical upshot: **arbitrary recorded-macro replay is not implemented
right now.** The `MacroEvent`/`MacroRepository`/`macro_record_screen.dart`
plumbing for capturing a real gesture via the readable mirror device still
exists in the codebase (recording itself works fine, when done deliberately
and without a competing reader on the mirror device), and `macroActionShell`
already reconstructs simple taps and swipes from a captured event stream
using `input tap`/`input swipe` rather than raw replay — but the feature is
disabled in the action picker UI until it's been through more real-world
verification. If you're picking this back up: start from
`lib/core/trigger/action_shell.dart` and `lib/data/repositories/
macro_repository.dart`.

---

## 5. Root shell plumbing

Every privileged command in the app funnels through one class,
`RootShell.run()`, which does something slightly non-obvious: it never
hands the command to `su -c` as a literal string. Instead it base64-encodes
the command and pipes it through `base64 -d | sh`:

```
su -c "echo <base64> | base64 -d | sh"
```

This isn't quoting paranoia — it fixes a real, reproducible bug. When a
command is passed to `su -c "<literal text>"`, that literal text *is* the
running shell's `/proc/PID/cmdline` for its entire lifetime. A command that
both cleans up a stale process with `pkill -f "sh some/script.sh"` *and*,
elsewhere in that same text, contains the substring `sh some/script.sh`
(e.g. the very line that launches it) ends up matching **itself** —
`pkill` kills the shell mid-script, silently, before it ever reaches the
line that starts the daemon. This exact bug took down the trigger daemon's
start sequence in a way that looked like a hang, not a crash. Piping a
base64 blob through `sh` on stdin means the live process's argv is always
the same short, generic wrapper — it can never contain a substring of the
script it's actually running.

Both daemons (LED, triggers) follow the identical lifecycle pattern:

1. `start()` kills any previous instance (`kill_tree`, see below), writes
   the freshly-generated script to `/data/local/tmp/f4gt_*/daemon.sh`,
   touches an `enabled` marker, and launches it detached
   (`nohup sh daemon.sh > daemon.log 2>&1 &`), then verifies the PID it
   recorded is actually alive before reporting success back to Dart.
2. `stop()` kills the recorded PID (and its full process tree — see below),
   removes the `enabled` marker, and double-checks the PID is actually
   dead before reporting success, rather than trusting the kill's exit
   code blindly.
3. `pollStatus()` reads the PID-liveness + the daemon's own heartbeat file
   on a timer, so the UI's idea of "running" always reflects the real OS
   state, not just what the app *asked* to happen.

### `kill_tree`: killing a daemon and everything it spawned

Stopping the trigger daemon needs to kill not just the top-level shell, but
the `getevent | while read` pipeline underneath it (and, for gestures mode,
short-lived background subshells waiting out the double-press window).
`kill_tree` does this as a single-pass `awk` script rather than the more
obvious recursive approach (spawn a fresh `awk`/`ps` per generation) —
walking `/proc/*/status` once, building the whole PPid map in memory, then
doing an iterative stack-based traversal from the target PID:

```sh
kill_tree() {
    victims=$(awk -v root="$1" '
        FNR == 1 { pid = FILENAME; sub(/.*\/proc\//, "", pid); sub(/\/status$/, "", pid) }
        /^PPid:/ { ppid[pid] = $2 }
        END {
            top = 1; stack[0] = root
            while (top > 0) {
                top--; cur = stack[top]
                for (p in ppid) if (ppid[p] == cur) { print p; stack[top++] = p }
            }
        }
    ' /proc/[0-9]*/status 2>/dev/null)
    for v in $victims; do kill "$v" 2>/dev/null; done
    kill "$1" 2>/dev/null
}
```

On a real device with several hundred live processes this runs in well
under 150ms — the earlier recursive version could occasionally exceed the
app's own timeout on a loaded system, which surfaced as "stop doesn't
work" even though it eventually would have.

### Surviving a reboot

Both daemons are plain files under `/data/local/tmp`, which does **not**
survive a reboot — nothing there does. `BootReceiver.kt` (native Kotlin,
since Dart isn't running at boot time) listens for `BOOT_COMPLETED` and, if
the `enabled` marker file the app touches on daemon start is still present
from before the reboot, just replays `nohup sh daemon.sh &` for both
subsystems. It re-launches the *exact same script* the app generated last
time — it doesn't regenerate anything from Flutter-side settings, so app
and boot-time behaviour can never drift apart.

---

## 6. App structure (Flutter side)

Standard `flutter_bloc` layering, one repository per hardware subsystem:

```
lib/
├── core/
│   ├── root/root_shell.dart          # su -c wrapper (§5)
│   ├── led/                          # LedScriptBuilder, aw22xxx effect table, paths
│   └── trigger/                      # TriggerScriptBuilder, action shell, kill_tree, touch device probing
├── data/
│   ├── models/                       # LedProfile, TriggerProfile, TriggerAction, DaemonStatus — all JSON round-trippable, persisted via shared_preferences
│   └── repositories/                 # LedRepository, TriggerRepository, MacroRepository — the only things allowed to touch RootShell
├── bloc/                             # one Bloc/Cubit per screen-level concern (daemon lifecycle, trigger test runner, root-access gate, profile editing)
└── presentation/
    ├── nav/                          # 4-tab shell: Home / LED / Triggers / Settings
    └── screens/…                     # one folder per tab, plus shared widgets (LED chip 3D preview, phone-trigger diagram, colour editor)
```

BLoCs never call `RootShell` directly — everything privileged goes
`Bloc → Repository → RootShell`, which keeps every actual `su` invocation
grep-able in three files.

---

## Building & installing

```sh
flutter pub get
flutter build apk --release
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

Root access has to be (re-)granted per install in Magisk/KernelSU, since a
fresh APK is a fresh signature as far as the root manager is concerned.

Pushes to `main` also build and publish a release APK automatically via
`.github/workflows/release.yml` — check the Releases page for a prebuilt
artifact rather than building locally, unless you're changing code.

---

## Roadmap

- Arbitrary macro (recorded tap/swipe sequence) replay for triggers, once
  the mirror-device recording path has more real-world verification behind
  it — see §4's dead-end writeup for exactly where this stands and why.

## Credits

The LED effect table, sysfs semantics, and byte-order quirk were all
reverse-engineered against real kernel/firmware sources published by the
Ingres-Centre GitHub organisation — specifically
`android_kernel_xiaomi_sm8450` (the `aw22xxx_led` and `xm_gamekey` drivers)
and `proprietary_vendor_xiaomi_ingres` (the actual `aw22xxx_cfg_*.bin`
firmware blobs). This app owes its accuracy to that source being public.
