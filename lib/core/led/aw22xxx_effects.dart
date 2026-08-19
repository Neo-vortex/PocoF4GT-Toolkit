/// The aw22xxx driver's real firmware effect table, reverse-engineered from
/// `drivers/leds/leds-aw22xxx.c` (`aw22xxx_cfg_name[]`) in the device's own
/// kernel source (Ingres-Centre/android_kernel_xiaomi_sm8450), and verified
/// against the actual `aw22xxx_cfg_*.bin` blobs shipped in
/// Ingres-Centre/proprietary_vendor_xiaomi_ingres. The driver only
/// recognises indices 0-18 — anything higher fails silently inside
/// `aw22xxx_cfg_update()` (the LED just doesn't change), which is why the
/// old raw 0-63 slider could put the app in a dead state.
///
/// [colorizable] marks effects whose .bin actually populates the page-1
/// `0x10-0x2a` byte range `aw22xxx_cfg_loaded` substitutes from the
/// driver's `rgb` sysfs slots — confirmed by parsing the real files, not
/// guessed: 1, 2, 3, 4, 5 all reference it (3/4/5 are baked fully BLACK
/// with no seeding — Collision/Skyline/Flower render invisible without a
/// custom colour, not just "less exciting"). 6/7 (the two Music effects)
/// have zero bytes in that range — recolouring them is a no-op — and 8-18
/// bake their own genuine non-zero colour, which `rgb` must NOT override.
/// [breathing] marks the one effect (2) whose .bin has real bytes in the
/// `frq` substitution range; writing `frq` before any other effect is
/// silently ignored (the byte offsets `aw22xxx_cfg_loaded` substitutes at
/// simply don't exist in those files).
class AwEffect {
  final int index;
  final String name;
  final String description;
  final bool colorizable;
  final bool breathing;
  final bool audioReactive;

  const AwEffect({
    required this.index,
    required this.name,
    required this.description,
    this.colorizable = false,
    this.breathing = false,
    this.audioReactive = false,
  });
}

class AwEffects {
  AwEffects._();

  /// Highest valid effect index the firmware table actually defines.
  static const int maxIndex = 18;

  static const List<AwEffect> all = [
    AwEffect(index: 0, name: 'Off', description: 'LED disabled'),
    AwEffect(
      index: 1,
      name: 'Solid',
      description: 'Steady on, recoloured to your R/G/B',
      colorizable: true,
    ),
    AwEffect(
      index: 2,
      name: 'Breathe',
      description: 'Smooth fade in/out, speed set below',
      colorizable: true,
      breathing: true,
    ),
    AwEffect(
      index: 3,
      name: 'Collision',
      description: 'Sharp impact-style flash, recoloured to your R/G/B',
      colorizable: true,
    ),
    AwEffect(
      index: 4,
      name: 'Skyline',
      description: 'Traveling light pattern, recoloured to your R/G/B',
      colorizable: true,
    ),
    AwEffect(
      index: 5,
      name: 'Flower',
      description: 'Blooming, multi-stage pattern, recoloured to your R/G/B',
      colorizable: true,
    ),
    AwEffect(
      index: 6,
      name: 'Music · Skyline',
      description: 'Skyline pattern reacting to audio (fixed colour — needs '
          'the phone speaker physically wired to the LED chip\'s audio-in '
          'pin; not guaranteed on every unit)',
      audioReactive: true,
    ),
    AwEffect(
      index: 7,
      name: 'Music · Flower',
      description: 'Flower pattern reacting to audio (fixed colour — same '
          'hardware caveat as Music · Skyline)',
      audioReactive: true,
    ),
    AwEffect(index: 8, name: 'Red · 13', description: 'Preset red pattern (variant 13)'),
    AwEffect(index: 9, name: 'Green · 13', description: 'Preset green pattern (variant 13)'),
    AwEffect(index: 10, name: 'Blue · 13', description: 'Preset blue pattern (variant 13)'),
    AwEffect(index: 11, name: 'Red · 24', description: 'Preset red pattern (variant 24)'),
    AwEffect(index: 12, name: 'Green · 24', description: 'Preset green pattern (variant 24)'),
    AwEffect(index: 13, name: 'Blue · 24', description: 'Preset blue pattern (variant 24)'),
    AwEffect(index: 14, name: 'Red · Solid', description: 'Fixed solid red'),
    AwEffect(index: 15, name: 'Green · Solid', description: 'Fixed solid green'),
    AwEffect(index: 16, name: 'Blue · Solid', description: 'Fixed solid blue'),
    AwEffect(index: 17, name: 'Yellow · Solid', description: 'Fixed solid yellow'),
    AwEffect(index: 18, name: 'Game', description: 'Gaming-trigger preset pattern'),
  ];

  /// Effect indices whose .bin actually reads back `rgb` — these need it
  /// seeded before `cfg` is written with anything other than 1, or they
  /// render however their firmware happens to bake page-1 0x10-0x2a: black
  /// for 3/4/5, a fixed default (white, for 1) otherwise.
  static const colorizableIndices = {1, 2, 3, 4, 5};

  /// Effect indices whose .bin has real bytes in the `frq` substitution
  /// range — currently just Breathe. Writing `frq` before any other
  /// effect (including the two Music ones) is a silent no-op.
  static const breathingIndices = {2};

  static AwEffect byIndex(int index) =>
      all.firstWhere((e) => e.index == index, orElse: () => all[0]);
}

/// The driver's `aw22xxx_imax_name` table, truncated to indices 0-7 —
/// `aw22xxx_imax_store()` hard-clamps anything above 7 (AW22XXX_IMAX_LIMIT)
/// back down to 20mA, so higher indices exist in the chip's table but are
/// unreachable through this kernel driver.
class AwImax {
  AwImax._();

  static const List<int> milliamps = [2, 3, 4, 6, 9, 10, 15, 20];

  static const int maxIndex = 7;

  static String label(int index) => '${milliamps[index.clamp(0, maxIndex)]}mA';
}
