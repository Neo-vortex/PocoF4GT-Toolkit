/// Shell snippet (a `sh` function) that kills a PID and every process
/// descended from it, in one pass.
///
/// The trigger daemon's main loop is `getevent | while read ...; done` —
/// a pipeline, so `getevent` and the read loop are *children* of the
/// daemon's own recorded PID, not that PID itself. A plain `kill $PID`
/// only stops the parent shell and leaves those children running as
/// orphans, which keep firing whatever action was baked into the *old*
/// script forever.
///
/// An earlier version of this fix walked `/proc` recursively, spawning a
/// fresh `awk` process to check every single process on the phone at
/// every level of recursion — enough forking to risk taking longer than
/// the app's own start/stop timeout. This version reads every
/// `/proc/*/status` once, builds the whole pid->ppid map in a single
/// `awk` process, and walks it in memory — one process spawned total.
/// Verified directly on a POCO F4 GT over adb: 138ms against ~800 live
/// processes, correctly killing a real `sleep | while read` pipeline
/// tree end to end.
const String killTreeFn = '''
kill_tree() {
    victims=\$(awk -v root="\$1" '
        FNR == 1 { pid = FILENAME; sub(/.*\\/proc\\//, "", pid); sub(/\\/status\$/, "", pid) }
        /^PPid:/ { ppid[pid] = \$2 }
        END {
            top = 1
            stack[0] = root
            while (top > 0) {
                top--
                cur = stack[top]
                for (p in ppid) {
                    if (ppid[p] == cur) {
                        print p
                        stack[top++] = p
                    }
                }
            }
        }
    ' /proc/[0-9]*/status 2>/dev/null)
    for v in \$victims; do
        kill "\$v" 2>/dev/null
    done
    kill "\$1" 2>/dev/null
}
''';
