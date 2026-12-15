'use strict';
// Command-line entry point and compatibility with pre-0.2 VS Code clients.
const { spawn } = require('node:child_process');
const path = require('node:path');
const { previewCommand } = require('./preview_command.cjs');
const { executable, args } = previewCommand(path.dirname(__dirname));
const child = spawn(executable, [...args, ...process.argv.slice(2)], {
  stdio: ['inherit', 'inherit', 'inherit', 'ipc'], windowsHide: true,
});
if (process.connected) {
  process.on('message', message => { if (child.connected) child.send(message); });
  child.on('message', message => { if (process.connected) process.send(message); });
  process.once('disconnect', () => { if (child.connected) child.disconnect(); });
}
for (const signal of ['SIGINT', 'SIGTERM']) {
  process.once(signal, () => { if (child.connected) child.disconnect(); });
}
child.once('error', error => { console.error(error.message); process.exitCode = 1; });
child.once('close', code => {
  if (process.connected) process.disconnect();
  process.exitCode = code ?? 1;
});
