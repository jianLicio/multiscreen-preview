'use strict';
const fs = require('node:fs');
const path = require('node:path');
const os = require('node:os');

// Resolve only data here. Never load a workspace's JS into the extension host.
function previewCommand(root) {
  const manifest = path.join(root, 'tool/runtime.json');
  if (!fs.existsSync(manifest)) {
    return { executable: 'node', args: [path.join(root, 'tool/run.cjs')] };
  }
  const { targets } = JSON.parse(fs.readFileSync(manifest, 'utf8'));
  const digest = targets[process.platform + '-' + process.arch];
  if (!/^[a-f0-9]{64}$/.test(digest)) throw new Error('No preview runtime for this platform.');
  const directory = path.join(os.homedir(), '.multiscreen-preview', 'runtime', digest);
  const executable = path.join(directory, process.platform === 'win32' ? 'node.exe' : 'node');
  const start = path.join(directory, 'start.cjs');
  if (!fs.existsSync(executable) || !fs.existsSync(start)) {
    throw new Error('Run dart run multiscreen_preview:setup in your Flutter app first.');
  }
  return { executable, args: [start, 'run'] };
}

module.exports = { previewCommand };
