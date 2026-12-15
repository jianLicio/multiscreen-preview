'use strict';
const path = require('node:path');
const { previewCommand } = require('./preview_command.cjs');
const { executable } = previewCommand(path.dirname(__dirname));
try {
  module.exports = require(path.join(path.dirname(executable), 'engine.cjs'));
} catch (error) {
  if (!error.message.includes('cachedDataRejected')) throw error;
  throw new Error('Use the Node.js runtime installed by Multiscreen Preview: ' + executable);
}
