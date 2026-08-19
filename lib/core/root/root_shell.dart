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
  Future<ShellResult> run(String command, {Duration? timeout}) async {
    try {
      final process = Process.run('su', ['-c', command]);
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
