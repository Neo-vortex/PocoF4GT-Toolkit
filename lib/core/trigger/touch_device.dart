/// Shell snippet (`sh` function) that finds the touchscreen's readable
/// `/dev/input/eventN` node for *recording* — the device that advertises
/// absolute multitouch coordinates — rather than by name, since that
/// varies by panel vendor.
///
/// The real POCO F4 GT panel driver ("fts") isn't the only thing on this
/// phone that advertises `ABS_MT_POSITION_X` — there's a second device
/// literally named "touch-injector" with byte-for-byte identical
/// capabilities (same ranges, same `INPUT_PROP_DIRECT`), almost
/// certainly part of a system gaming-overlay feature. Recording needs
/// this mirror, not the real device: Android's own input stack holds an
/// exclusive `EVIOCGRAB` on the real hardware node, which blocks every
/// other reader regardless of privilege (root doesn't bypass it, it's
/// kernel-level event routing, not a permission check). "touch-injector"
/// existing as a separately-readable device that mirrors real touches is
/// almost certainly the whole point of it — confirmed on-device: reading
/// it during a real physical tap captures the same coordinates the panel
/// actually saw.
///
/// Replay is a different story — see [macroActionShell] in
/// `action_shell.dart` for why writing raw events back to *either* of
/// these devices doesn't work on this ROM, and what's used instead.
///
/// Prefers a device whose name suggests it's the injector/mirror; if
/// this phone doesn't have one, falls back to any non-`uinput`
/// touch-capable device rather than failing outright, since on a phone
/// without this quirk the real device probably *is* readable.
const String findRecordTouchDeviceFn = '''
find_record_touch_device() {
    getevent -pl 2>/dev/null | awk '
        /^add device/ { path = \$4; is_inject = 0; is_uinput = 0 }
        /name:/ { if (\$0 ~ /[Ii]nject/) is_inject = 1; if (\$0 ~ /uinput/) is_uinput = 1 }
        /ABS_MT_POSITION_X/ {
            if (is_inject && !found) { print path; found = 1; exit }
            if (!is_uinput && fallback == "") { fallback = path }
        }
        END { if (!found && fallback != "") print fallback }
    '
}
''';
