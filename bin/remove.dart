import 'dart:io';

import 'setup.dart' show installRuntime;

Future<void> main(List<String> args) async {
  try {
    // Use the same checksum-verified tool as setup. Never run setup or
    // install the editor extension while removing a project integration.
    final runtime = await installRuntime(null);
    final process = await Process.start('${runtime.path}/configure.exe', [
      '--remove',
      ...args,
    ], mode: ProcessStartMode.inheritStdio);
    exitCode = await process.exitCode;
  } catch (error) {
    stderr.writeln('Could not start Multiscreen Preview removal. $error');
    exitCode = 1;
  }
}
