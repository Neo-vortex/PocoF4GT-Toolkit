import 'dart:convert';
import 'dart:io';

/// Result of a root shell command.
class ShellResult {
  final int exitCode;
  final String stdout;
  final String stderr;

  const ShellResult({
    required this.exitCode,
    required this.stdout,
    required this.stderr,
  });

  bool get ok => exitCode == 0;
}

/// Thin wrapper around `su -c`. Every privileged operation the app performs
/// (reading/writing sysfs LED nodes, managing the background daemon script)
/// goes through this single choke point.
class RootShell {
  const RootShell();

  /// Runs [command] as root via `su -c`. Returns a [ShellResult]; never
  /// throws for a non-zero exit code (callers inspect [ShellResult.ok]).
  ///
  /// The command is never handed to `su -c` as a literal argument — it's
  /// base64-encoded and piped into `sh` on stdin instead
  /// (`su -c "echo <b64> | base64 -d | sh"`). This isn't just quoting
  /// hygiene: a literal `su -c "<command text>"` means the *interpreting
  /// shell's own* `/proc/PID/cmdline` is that entire command text for as
  /// long as it runs. Any command that both (a) does something like
  /// `pkill -f "sh some/script.sh"` to clean up a stale process and (b)
  /// also, elsewhere in that same text, contains `sh some/script.sh`
  /// (e.g. the very line that launches it) ends up matching *itself* —
  /// pkill kills the shell that's still in the middle of running it. Hit
  /// exactly this with the trigger daemon's start command: it would kill
  /// itself before ever reaching the line that starts the daemon,
  /// silently, with no output. Piping the decoded script into `sh` via
  /// stdin means the live process's own cmdline is just the short,
  /// generic `sh -c "echo ... | base64 -d | sh"` wrapper — it can never
  /// contain a substring of the script it's running.
  Future<ShellResult> run(String command, {Duration? timeout}) async {
    final encoded = base64Encode(utf8.encode(command));
    final wrapped = 'echo $encoded | base64 -d | sh';
    try {
      final process = Process.run('su', ['-c', wrapped]);
      final result = timeout == null
          ? await process
          : await process.timeout(
              timeout,
              onTimeout: () => ProcessResult(-1, -1, '', 'timed out'),
            );
      return ShellResult(
        exitCode: result.exitCode,
        stdout: result.stdout.toString(),
        stderr: result.stderr.toString(),
      );
    } on ProcessException catch (e) {
      return ShellResult(exitCode: -1, stdout: '', stderr: e.message);
    } catch (e) {
      return ShellResult(exitCode: -1, stdout: '', stderr: e.toString());
    }
  }

  /// Checks whether root access is available and grantable, by requesting
  /// a trivial privileged command and checking the effective uid.
  Future<bool> hasRoot() async {
    final result = await run('id -u', timeout: const Duration(seconds: 15));
    return result.ok && result.stdout.trim() == '0';
  }
}
