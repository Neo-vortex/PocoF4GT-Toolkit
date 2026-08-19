# F4 GT Toolkit

A root-powered control app for the Xiaomi/Redmi **POCO F4 GT** ("ingres"),
covering two independent features:

- **LED** — drives the `aw22xxx_led` kernel driver's sysfs interface
  directly (`/sys/class/leds/aw22xxx_led/*`) for the back RGB notification
  LED: firmware effects, custom colours, breathing speed and max current.
- **Triggers** — maps the phone's physical shoulder triggers to synthetic
  on-screen taps for games, by watching the `xm_gamekey` kernel input
  device via root and injecting touches with `input motionevent`.

Both features run as small POSIX shell daemons started via `su`, matching
how the original community Magisk module for the LED worked, and how the
stock `gamekeyd` system service works for the triggers (whose own
binder-based configuration API is locked to a privileged system app —
this reimplements the same idea without needing that access).

See the in-app "How this works" notes on the Effects, Charging and
Triggers screens for the hardware details behind each feature.

## Getting Started

This is a Flutter project. See https://docs.flutter.dev/ for setup,
tooling and general Flutter documentation.
