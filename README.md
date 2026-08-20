# F4 GT Toolkit

A root-powered control app for the Xiaomi/Redmi **POCO F4 GT** (`ingres`) that gives you direct control over two pieces of hardware normally locked behind MIUI/HyperOS:

* The rear RGB notification LED
* The two pop-up shoulder triggers

No system-app privileges, custom ROM, kernel rebuild, or vendor modifications are required. The app uses root access and small shell daemons that communicate directly with the same kernel drivers used by the stock firmware.

---

## Screenshots

### App Overview

<table>
<tr>
<td align="center" width="50%">

<img src="https://github.com/user-attachments/assets/df7c6f85-5587-467e-aa63-0dca5c6c6bc2" width="280">

<br>

<b>App Overview</b>

</td>
<td align="center" width="50%">

<img src="https://github.com/user-attachments/assets/33813f33-2f7f-460f-bc8a-fe53fa57f9db" width="280">

<br>

<b>LED Configuration</b>

</td>
</tr>

<tr>
<td align="center" width="50%">

<img src="https://github.com/user-attachments/assets/b8d556f0-700f-4240-acc2-95412ca44c8a" width="280">

<br>

<b>LED Effects</b>

</td>
<td align="center" width="50%">

<img src="https://github.com/user-attachments/assets/633b8cdf-b244-40f9-8774-e34299158a99" width="280">

<br>

<b>3D LED Preview</b>

</td>
</tr>
</table>

### LED & Hardware Control

<table>
<tr>
<td align="center" width="50%">

<img src="https://github.com/user-attachments/assets/07a692a1-7444-4e38-b9e7-eaea7b47f61f" width="280">

<br>

<b>LED Effects</b>

</td>
<td align="center" width="50%">

<img src="https://github.com/user-attachments/assets/aeda60bc-a96c-400b-87d9-6537eb22349a" width="280">

<br>

<b>LED Settings</b>

</td>
</tr>

<tr>
<td align="center" width="50%">

<img src="https://github.com/user-attachments/assets/e382240f-1884-4363-b7e3-4e7266edbec0" width="280">

<br>

<b>Charging & Battery Effects</b>

</td>
<td align="center" width="50%">

<img src="https://github.com/user-attachments/assets/633b8cdf-b244-40f9-8774-e34299158a99" width="280">

<br>

<b>Live Hardware Preview</b>

</td>
</tr>
</table>

### Triggers & Configuration

<table>
<tr>
<td align="center" width="50%">

<img src="https://github.com/user-attachments/assets/59de308f-397f-4ed3-adaa-e790e6bd4a36" width="280">

<br>

<b>Trigger Configuration</b>

</td>
<td align="center" width="50%">

<img src="https://github.com/user-attachments/assets/f21152cc-dbf4-49e2-9790-2f2ddb88a51b" width="280">

<br>

<b>Trigger Actions</b>

</td>
</tr>
</table>

---

# 1. What This Is

F4 GT Toolkit exposes low-level hardware functionality from the POCO F4 GT through a Flutter application and two root-powered shell daemons.

## Features

### LED

* Drives the `aw22xxx_led` kernel driver directly over sysfs.
* Does not require a HAL, vendor service, or Magisk module at runtime.
* Automatically reacts to:

  * Full charge
  * Charging
  * Low battery
  * Unread notifications
* Each state can be independently enabled and configured with its own colour, brightness, and effect.
* Includes 19 built-in firmware effects:

  * Solid
  * Breathe
  * Collision
  * Skyline
  * Flower
  * Two audio-reactive patterns
  * A collection of fixed presets
* Supports fully custom RGB colours and brightness.
* Adjustable maximum drive current from **2–20 mA**.
* Adjustable breathing pulse speed.
* Includes a live 3D chip visualisation for previewing colours.
* Runs as a background polling daemon.
* Default polling interval is 2 seconds.
* Can restart automatically after reboot.

### Triggers

* Maps the two physical shoulder buttons to Android on-screen taps.
* Allows games that do not natively support POCO hardware triggers to use them.
* Supports **Direct mode**:

  * Touch DOWN happens immediately when the trigger is pressed.
  * Touch UP happens immediately when the trigger is released.
  * The resulting touch duration matches the physical button hold.
* Supports **Gestures mode**:

  * Tap
  * Long press
  * Double press
* Actions can be mapped to:

  * Screen taps
  * Lock
  * Volume
  * Back
  * Home
  * Recents
  * Screenshot
  * Launching an application
* Includes a phone-shaped trigger diagram showing the physical position of each trigger.

---

# 2. Requirements

> **Important:** This is not a generic Android application.

The application communicates with hardware through exact sysfs and evdev paths. These paths are specific to the POCO F4 GT and compatible devices.

## Supported Hardware

You need a **POCO F4 GT (`ingres`)**, or another device shipping the exact same drivers:

```text
/sys/class/leds/aw22xxx_led
```

and an input device named:

```text
xm_gamekey
```

The application does not install or provide these drivers.

If those interfaces do not exist on the device, the application has nothing to attach to and the corresponding features will not work.

The daemons check for the required hardware during startup and report an error status instead of crashing.

## Root

The device must have a working `su` binary.

The application has been tested with HyperOS on the POCO F4 GT rooted using **KernelSU** and also works with Magisk.

The application simply executes:

```sh
su -c
```

for privileged operations.

## Android Environment

The bundled scripts assume a reasonably standard AOSP-derived Android environment containing:

```text
sh
awk
getevent
sendevent
dumpsys
```

These are expected to be available on standard AOSP derivatives.

## Root Permission

Root access must be granted specifically to the application.

There is no non-root mode.

Operations such as:

```text
/sys/class/power_supply/battery/status
```

and:

```text
/sys/class/leds/aw22xxx_led/rgb
```

are accessed through `su -c`.

---

# 3. Architecture

The application deliberately avoids a native Android background service, JNI layer, or custom HAL.

The Flutter application generates two POSIX shell scripts:

```text
Flutter
   │
   ├── LedScriptBuilder
   │       │
   │       └── LED daemon
   │
   └── TriggerScriptBuilder
           │
           └── Trigger daemon
```

The generated scripts are base64 encoded and executed through root:

```sh
su -c "echo <base64> | base64 -d | sh"
```

The scripts run as detached background processes:

```sh
nohup sh daemon.sh > daemon.log 2>&1 &
```

Runtime files are stored under:

```text
/data/local/tmp/f4gt_led
/data/local/tmp/f4gt_triggers
```

Each daemon:

1. Runs independently from the Flutter application.
2. Polls or watches the relevant hardware.
3. Writes a heartbeat/status file.
4. Stores its PID in a pidfile.
5. Can be stopped independently.
6. Can be restarted after boot.

The Flutter application periodically reads those files to display the real daemon state.

## Why Shell?

This approach has several advantages:

* No native Android service is required.
* No JNI is required.
* No custom HAL is required.
* No additional Android permissions are needed beyond root.
* The daemons are independent of the Flutter process.
* They continue operating while the app is closed.
* They are not attached to the application process after launch.
* They are easy to inspect and debug.

For example:

```sh
cat /data/local/tmp/f4gt_led/daemon.sh
```

shows exactly what is running on the device.

---

# 4. LED Subsystem

## The Chip

The rear RGB LED is controlled by an **Awinic AW22xxx** RGB LED controller.

The Xiaomi kernel exposes the controller through:

```text
/sys/class/leds/aw22xxx_led/
```

The important interfaces are:

```text
/sys/class/leds/aw22xxx_led/
├── hwen
├── imax
├── effect
├── cfg
├── rgb
├── frq
└── brightness
```

### `hwen`

Hardware enable:

```text
0 = disabled
1 = enabled
```

Toggling the value from `0 → 1` performs a full chip reset.

This means every register, including `imax`, returns to its power-on state.

### `imax`

Maximum LED drive current.

The driver accepts indices `0–7`.

Values above `7` are clamped by the driver.

### `effect`

Selects the firmware animation:

```text
0–18
```

### `cfg`

Controls how firmware effects are loaded.

The two important modes are:

```text
cfg = 1
cfg = 2
```

### `rgb`

Per-slot colour table.

The format is:

```text
<slot 0-8> <6 hex characters>
```

### `frq`

Breathing timing:

```text
0–4032 ms
```

### `brightness`

Global brightness:

```text
0–255
```

Writing a value greater than zero also causes the driver to force task 0 to a built-in pattern.

---

## Reverse Engineering

These interfaces are not publicly documented.

Their behaviour was reconstructed from:

* The actual Xiaomi kernel driver.
* The shipped firmware blobs.
* Runtime behaviour on the physical device.

Relevant sources include:

```text
Ingres-Centre/android_kernel_xiaomi_sm8450
drivers/leds/leds-aw22xxx.c
```

and:

```text
Ingres-Centre/proprietary_vendor_xiaomi_ingres
aw22xxx_cfg_*.bin
```

This means the LED implementation is based on the actual driver and firmware rather than assumptions made from observed behaviour.

---

## The `cfg=1` vs `cfg=2` Trap

This is the most important detail when working with the AW22xxx controller.

There is **no register that simply means "display this arbitrary 24-bit RGB colour immediately."**

The controller primarily plays firmware-defined animation programs.

The `rgb` sysfs interface acts as a substitution table for firmware effects that support it.

### `cfg = 1`

The effect's `.bin` data is loaded verbatim.

The `rgb` and `frq` values are ignored.

### `cfg = 2`

The driver modifies specific offsets in the firmware data using the supplied `rgb` and `frq` values before loading the effect.

Whether this actually changes the result depends on whether the selected firmware effect contains usable data at those offsets.

## Effect Compatibility

| Effect         | Reads `rgb` | Reads `frq` | Notes                             |
| -------------- | ----------: | ----------: | --------------------------------- |
| 1 · Solid      |         Yes |          No | Baked colour is white             |
| 2 · Breathe    |         Yes |         Yes | Only effect with real `frq` bytes |
| 3 · Collision  |         Yes |          No | Baked black                       |
| 4 · Skyline    |         Yes |          No | Baked black                       |
| 5 · Flower     |         Yes |          No | Baked black                       |
| 6/7 · Music    |          No |          No | Fixed colour                      |
| 8–18 · Presets |          No |          No | Colours are baked into firmware   |

For custom colour mode, the application:

1. Seeds all nine `rgb` slots.
2. Loads effect 1.
3. Uses `cfg=2`.

Named effects are handled differently. The RGB table is only seeded when the selected effect actually reads the RGB data.

---

## Brightness and Task 0

An earlier implementation attempted to manipulate `task0` and `task1` directly.

It appeared to work temporarily, but the next brightness write caused the driver to overwrite `task0`.

The driver's:

```text
aw22xxx_brightness_work()
```

function forces `task0` back to a built-in pattern when brightness changes.

Therefore colour and brightness are deliberately applied together in the same operation.

---

## RGB Byte Order

The `rgb` interface appears to suggest the order:

```text
R G B
```

but the actual hardware order is:

```text
B R G
```

This was determined empirically.

Moving the:

```text
R
```

slider changed blue.

Moving:

```text
G
```

changed red.

Moving:

```text
B
```

changed green.

This was a clean channel rotation rather than a random swap.

Consequently, the application packs colours as:

```sh
printf '%02x%02x%02x' B R G
```

rather than:

```sh
printf '%02x%02x%02x' R G B
```

This is intentional hardware compensation.

---

## Current Limiting

`imax` represents an index rather than a raw current value.

| Index | Current |
| ----: | ------: |
|     0 |    2 mA |
|     1 |    3 mA |
|     2 |    4 mA |
|     3 |    6 mA |
|     4 |    9 mA |
|     5 |   10 mA |
|     6 |   15 mA |
|     7 |   20 mA |

The chip boots at:

```text
index 0 = 2 mA
```

The kernel driver clamps values above index 7.

Therefore:

```text
7 = 20 mA
```

is the practical maximum available through this driver.

---

## LED Daemon

`LedScriptBuilder` converts a `LedProfile` into one self-contained shell script.

The profile contains:

* Enabled states
* Per-state effects
* Per-state colours
* Per-state brightness
* Battery threshold
* Poll interval
* Current limit
* Pulse speed

The daemon reads:

```text
/sys/class/power_supply/battery/status
/sys/class/power_supply/battery/capacity
```

It also checks:

```sh
dumpsys power
```

for device wakefulness and:

```sh
dumpsys notification
```

for active notifications.

The daemon determines one of:

```text
off
full
charging
lowbatt
notif
```

using the configured priority.

Hardware is only updated when the target state changes.

The update sequence includes:

```text
hwen reset
imax
colour/effect
cfg
```

The daemon also writes a heartbeat:

```text
TS=…
BATT=…
CAP=…
CNT=…
SCR=…
TARGET=…
```

The Flutter application polls this status file to display the live state.

---

## Performance Tweaks

An optional performance toggle performs several system-level adjustments:

* Changes the I/O scheduler to `mq-deadline`.
* Disables several per-queue accounting settings.
* Lowers the cached-process limit.

These are quality-of-life tweaks inherited from the community Magisk module that inspired the LED implementation.

They are unrelated to the AW22xxx hardware itself.

---

# 5. Trigger Subsystem

## Why Reimplement the Trigger Daemon?

The POCO F4 GT's physical shoulder buttons are exposed by the kernel as:

```text
xm_gamekey
```

with:

```text
KEY_F1
KEY_F2
```

press/release events.

The stock firmware already contains a daemon that handles these buttons.

Relevant components include:

```text
gamekeys/xm_gamekeys.c
daemon/src/gamekey/mod.rs
```

and:

```text
android_vendor_xiaomi_gamekey
```

The stock implementation ultimately exposes functionality through:

```text
org.ingres.gamekeys.ISettingsService
```

However, access to that interface is restricted to the privileged:

```text
gamekeys_app
```

SELinux domain.

A normal application cannot use the interface, even with root, without modifying SELinux policy.

Instead, F4 GT Toolkit directly reads the kernel input device from a root shell daemon.

---

## Trigger Input

The daemon locates the:

```text
xm_gamekey
```

device and reads it using:

```sh
getevent
```

It watches for:

```text
KEY_F1
KEY_F2
```

and translates them into Android touch or system actions.

---

## Direct Mode

In Direct mode:

```text
Physical button DOWN
        ↓
input motionevent DOWN
```

and:

```text
Physical button UP
        ↓
input motionevent UP
```

The generated touch therefore lasts exactly as long as the physical shoulder button is held.

This is useful for games where the held state matters, such as:

* Aiming
* Firing
* Fire-selection wheels
* Other continuous actions

---

## Gestures Mode

Gestures mode supports:

```text
Tap
Long press
Double press
```

Gesture classification happens on release because a tap and the first half of a double press are indistinguishable until the button is released.

The default timing values are:

```text
Long press: 450 ms
Double press window: 280 ms
```

The logic is:

```text
Button DOWN
     │
     └── wait for release
             │
             ├── >= 450 ms → Long press
             │
             └── < 450 ms
                    │
                    └── wait 280 ms
                           │
                           ├── second press → Double press
                           │
                           └── no second press → Tap
```

This introduces a small delay for ordinary taps but allows three distinct gestures to be detected from a single physical button.

---

## Synthetic Touch Injection

All generated touches use Android's own:

```sh
input
```

command.

Examples:

```sh
input tap x y
```

and:

```sh
input motionevent DOWN x y
input motionevent UP x y
```

The application deliberately does **not** use raw kernel event injection for normal trigger actions.

---

# 6. Why Raw `sendevent` Replay Does Not Work

An earlier implementation attempted to record touchscreen events using `getevent` and replay them using:

```sh
sendevent
```

This turned out to be unreliable on the tested ROM.

## The Touchscreen Devices

The actual touchscreen driver is exposed through an input device named:

```text
fts
```

There is also a second device named:

```text
touch-injector
```

The two devices have byte-for-byte identical capabilities and coordinate ranges.

The second device appears to be part of Xiaomi's own gaming macro infrastructure.

---

## `InputReader` Grab

Android's `InputReader` holds an exclusive:

```text
EVIOCGRAB
```

on the real touchscreen device.

Consequently, even root cannot reliably read the real touchscreen node directly.

The:

```text
touch-injector
```

device exists as a readable mirror suitable for recording.

---

## Why Replay Still Fails

Writing synthetic events using:

```sh
sendevent
```

to either device does not reliably create an Android-recognised touch.

This was tested by capturing an actual physical tap and replaying the captured events byte-for-byte.

The result was still:

```text
No touch
```

The mirror device was also inconsistent during synthetic bursts:

* Sometimes everything was captured.
* Sometimes nothing was captured.
* Sometimes individual fields were dropped.

This behaviour strongly suggests deliberate input hardening in the ROM rather than a simple shell-script problem.

---

## Why `input` Works

Android's:

```sh
input
```

command injects the event at the Android framework level.

It consistently produces a recognised touch.

Therefore every trigger action in the application uses:

```text
Physical trigger
       ↓
getevent
       ↓
Trigger daemon
       ↓
input
       ↓
Android framework
       ↓
Application
```

rather than:

```text
Physical trigger
       ↓
getevent
       ↓
sendevent
       ↓
Kernel touchscreen
```

---

## Current Macro Status

Arbitrary recorded macro replay is **not currently implemented**.

The codebase still contains the plumbing for recording:

```text
MacroEvent
MacroRepository
macro_record_screen.dart
```

Recording through the mirror device works when performed deliberately without a competing reader.

The:

```text
macroActionShell
```

can also reconstruct simple taps and swipes from captured events using:

```text
input tap
input swipe
```

rather than raw event replay.

However, the feature remains disabled in the action picker until it receives more real-world verification.

If development resumes on this feature, the relevant starting points are:

```text
lib/core/trigger/action_shell.dart
lib/data/repositories/macro_repository.dart
```

---

# 7. Root Shell Plumbing

All privileged operations pass through:

```text
RootShell.run()
```

The class intentionally does not pass arbitrary command text directly to:

```sh
su -c
```

Instead, commands are base64 encoded:

```sh
su -c "echo <base64> | base64 -d | sh"
```

## Why Base64?

This solves a real process-management problem.

When a literal command is passed to:

```sh
su -c "<command>"
```

the command can appear in the shell process's:

```text
/proc/PID/cmdline
```

This creates a problem when the script contains a command such as:

```sh
pkill -f "sh some/script.sh"
```

while also containing:

```sh
sh some/script.sh
```

The cleanup command can match the shell executing the script itself.

The result is:

```text
pkill
  ↓
matches current shell
  ↓
current shell dies
  ↓
daemon never starts
```

The failure looks like a hang rather than a conventional crash.

By passing the script through:

```text
base64 -d | sh
```

the process arguments contain only the generic wrapper.

The actual script contents are not present in the process command line.

---

# 8. Daemon Lifecycle

Both LED and trigger daemons follow the same lifecycle.

## Start

`start()`:

1. Kills any previous daemon instance.
2. Writes the newly generated script.
3. Stores it under `/data/local/tmp`.
4. Creates the `enabled` marker.
5. Starts the daemon using `nohup`.
6. Records the PID.
7. Verifies that the process is actually alive.
8. Reports success to Dart.

The launch command is effectively:

```sh
nohup sh daemon.sh > daemon.log 2>&1 &
```

---

## Stop

`stop()`:

1. Reads the recorded PID.
2. Kills the daemon.
3. Kills its process tree.
4. Removes the `enabled` marker.
5. Verifies that the process is actually dead.

The application does not blindly trust the exit code from `kill`.

---

## Status

`pollStatus()` periodically checks:

```text
PID liveness
+
daemon heartbeat
```

This means the UI reflects the actual OS state rather than merely remembering what the application last requested.

---

# 9. `kill_tree`

Stopping the trigger daemon requires killing more than the top-level shell.

The daemon contains:

```text
getevent
   │
   └── while read
          │
          └── gesture background processes
```

In Gestures mode there can also be short-lived background subshells waiting for the double-press timeout.

`kill_tree` therefore walks the process hierarchy and terminates the entire process tree.

The implementation reads:

```text
/proc/*/status
```

once, builds a parent-to-child map, and performs an iterative stack traversal.

```sh
kill_tree() {
    victims=$(awk -v root="$1" '
        FNR == 1 {
            pid = FILENAME
            sub(/.*\/proc\//, "", pid)
            sub(/\/status$/, "", pid)
        }

        /^PPid:/ {
            ppid[pid] = $2
        }

        END {
            top = 1
            stack[0] = root

            while (top > 0) {
                top--
                cur = stack[top]

                for (p in ppid)
                    if (ppid[p] == cur) {
                        print p
                        stack[top++] = p
                    }
            }
        }
    ' /proc/[0-9]*/status 2>/dev/null)

    for v in $victims; do
        kill "$v" 2>/dev/null
    done

    kill "$1" 2>/dev/null
}
```

On a real device with several hundred processes, this completes in well under 150 ms.

The previous recursive implementation could occasionally exceed the application's timeout on a loaded system, making a successful stop appear to have failed.

---

# 10. Surviving Reboot

Files under:

```text
/data/local/tmp
```

do not survive a reboot.

The generated scripts therefore cannot simply rely on the filesystem surviving.

Instead, the application uses:

```text
BootReceiver.kt
```

The native Kotlin receiver listens for:

```text
BOOT_COMPLETED
```

If the daemon was enabled before the reboot, the corresponding marker is recreated and the receiver launches the stored daemon script.

The boot process effectively does:

```text
Android boot
    ↓
BOOT_COMPLETED
    ↓
BootReceiver
    ↓
check enabled state
    ↓
launch daemon.sh
```

The receiver replays the exact script generated by Flutter.

It does not regenerate the configuration.

This ensures that the runtime configuration cannot drift between:

```text
Flutter configuration
```

and:

```text
boot-time configuration
```

---

# 11. Flutter Application Structure

The Flutter side uses a standard `flutter_bloc` architecture with one repository per hardware subsystem.

```text
lib/
├── core/
│   ├── root/
│   │   └── root_shell.dart
│   │
│   ├── led/
│   │   ├── LedScriptBuilder
│   │   ├── AW22xxx effect table
│   │   └── hardware paths
│   │
│   └── trigger/
│       ├── TriggerScriptBuilder
│       ├── action shell
│       ├── kill_tree
│       └── touch device probing
│
├── data/
│   ├── models/
│   │   ├── LedProfile
│   │   ├── TriggerProfile
│   │   ├── TriggerAction
│   │   └── DaemonStatus
│   │
│   └── repositories/
│       ├── LedRepository
│       ├── TriggerRepository
│       └── MacroRepository
│
├── bloc/
│   ├── daemon lifecycle
│   ├── trigger test runner
│   ├── root access gate
│   └── profile editing
│
└── presentation/
    ├── nav/
    │   └── Home / LED / Triggers / Settings
    │
    └── screens/
        ├── LED
        ├── Triggers
        ├── Settings
        └── shared widgets
```

The shared UI components include:

* LED chip 3D preview
* Phone trigger diagram
* Colour editor

---

## Dependency Direction

BLoCs never access `RootShell` directly.

The dependency chain is:

```text
Bloc
 ↓
Repository
 ↓
RootShell
 ↓
su
 ↓
Android / kernel
```

This keeps privileged operations isolated and makes every actual `su` invocation easy to locate and audit.

---

# 12. Runtime Data Flow

## LED

```text
Flutter UI
    ↓
LedProfile
    ↓
LedRepository
    ↓
LedScriptBuilder
    ↓
RootShell
    ↓
su -c
    ↓
LED daemon
    ↓
/sys/class/leds/aw22xxx_led
```

The daemon independently monitors:

```text
Battery
Power state
Notifications
Wakefulness
```

and translates those conditions into an LED state.

---

## Triggers

```text
Physical shoulder button
        ↓
xm_gamekey
        ↓
getevent
        ↓
Trigger daemon
        ↓
Gesture classification
        ↓
Action
        ↓
Android input
```

---

# 13. Hardware State Priority

The LED daemon can choose between:

```text
off
full
charging
lowbatt
notif
```

The selected target is calculated from the current battery and system state.

The daemon only programs the LED when the target changes.

This avoids continuously rewriting the LED controller every polling interval.

---

# 14. Building & Installing

Install Flutter dependencies:

```sh
flutter pub get
```

Build a release APK:

```sh
flutter build apk --release
```

Install it using ADB:

```sh
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

After installing a new APK, root access may need to be granted again in Magisk or KernelSU because a newly installed APK is treated as a new application/signature by the root manager.

---

## Prebuilt Releases

Pushes to `main` automatically build and publish a release APK through:

```text
.github/workflows/release.yml
```

If you are not modifying the source code, using the prebuilt release artifact is preferable to building locally.

---

# 15. Debugging

Because the daemons are plain shell scripts, they can be inspected directly on the device.

### LED Daemon

```sh
su -c 'cat /data/local/tmp/f4gt_led/daemon.sh'
```

### LED Log

```sh
su -c 'cat /data/local/tmp/f4gt_led/daemon.log'
```

### Trigger Daemon

```sh
su -c 'cat /data/local/tmp/f4gt_triggers/daemon.sh'
```

### Trigger Log

```sh
su -c 'cat /data/local/tmp/f4gt_triggers/daemon.log'
```

The generated files make the runtime behaviour inspectable without needing a debugger attached to the Flutter application.

---

# 16. Reverse Engineering Notes

A significant portion of this project was built by investigating the actual device rather than relying only on public Android APIs.

The investigation covered:

```text
Kernel drivers
Firmware blobs
Sysfs interfaces
Linux input devices
Android input handling
Stock gamekey daemon
Vendor services
SELinux restrictions
Magisk/KernelSU behaviour
```

The most important discoveries were:

## LED

* The AW22xxx controller is firmware-driven.
* `rgb` is a substitution table rather than a direct RGB register.
* `cfg=1` and `cfg=2` have fundamentally different behaviour.
* Only some firmware effects consume RGB data.
* The physical colour byte order is `B R G`.
* Brightness writes can reset task selection.
* `imax` is an index rather than a raw current value.

## Triggers

* The shoulder buttons are exposed as `KEY_F1` and `KEY_F2`.
* The stock Xiaomi daemon uses a privileged Binder interface.
* That interface is inaccessible to ordinary applications because of SELinux restrictions.
* Root access is sufficient to read the underlying `xm_gamekey` input device.
* Raw `sendevent` touchscreen replay is unreliable on the tested ROM.
* Android's `input` command provides reliable framework-level injection.
* `touch-injector` provides a readable touchscreen event mirror for recording.

---

# 17. Known Limitations

## Hardware Compatibility

The application is tightly coupled to:

```text
POCO F4 GT / ingres
```

or hardware exposing the same:

```text
aw22xxx_led
xm_gamekey
```

interfaces.

It is not intended to be a universal RGB or gaming-trigger application.

## Root Required

There is no non-root fallback.

## Arbitrary Macro Replay

Recorded macro replay is currently disabled.

Recording infrastructure exists, but raw event replay requires additional verification on real-world devices.

## Firmware Effects

The available LED effects are constrained by the firmware shipped with the device.

The application cannot create arbitrary firmware animation programs merely by writing to sysfs.

---

# 18. Roadmap

* Complete verification of arbitrary recorded macro replay.
* Re-enable recorded tap/swipe actions once the mirror-device approach is sufficiently validated.
* Continue documenting additional AW22xxx firmware behaviour as more effects are reverse-engineered.

---

# 19. Credits

The LED effect table, sysfs semantics, firmware behaviour, and RGB byte-order quirk were reverse-engineered using public sources from the **Ingres-Centre** GitHub organisation.

Relevant repositories include:

```text
android_kernel_xiaomi_sm8450
android_kernel_xiaomi_sm8450-modules
proprietary_vendor_xiaomi_ingres
android_vendor_xiaomi_gamekey
```

In particular, the project relies on the publicly available:

```text
aw22xxx_led
xm_gamekey
```

kernel drivers and:

```text
aw22xxx_cfg_*.bin
```

firmware blobs.

The availability of these sources made it possible to reproduce the hardware behaviour accurately rather than treating the device as a black box.

---

# License

See the repository's license file for licensing information.
