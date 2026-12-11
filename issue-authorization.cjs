'use strict';

const fs = require('node:fs');
const { sign } = require('node:crypto');

function issueAuthorization(privateKey, status, issuedAt = Date.now()) {
  if (!['active', 'disabled'].includes(status)) throw new Error('Set PREVIEW_ACCESS to active or disabled.');
  const payload = Buffer.from(JSON.stringify({
    product: 'multiscreen_preview', version: 1, status, issuedAt,
    expiresAt: issuedAt + 30 * 86_400_000,
  }));
  return {
    payload: payload.toString('base64'),
    signature: sign(null, payload, privateKey).toString('base64'),
  };
}

if (require.main === module) {
  const grant = issueAuthorization(process.env.PREVIEW_SIGNING_KEY, process.env.PREVIEW_ACCESS);
  fs.writeFileSync('authorization.json', JSON.stringify(grant, null, 2) + '\n');
}

module.exports = { issueAuthorization };
