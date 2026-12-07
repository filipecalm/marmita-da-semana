import { mkdirSync, writeFileSync, chmodSync } from 'node:fs';
import { resolve, join } from 'node:path';
for (const name of ['ANDROID_KEYSTORE_BASE64', 'ANDROID_KEYSTORE_PASSWORD', 'ANDROID_KEY_ALIAS', 'ANDROID_KEY_PASSWORD']) {
  if (!process.env[name]) throw new Error(`Missing repository secret: ${name}`);
}
const encoded = process.env.ANDROID_KEYSTORE_BASE64.replace(/\s/g, '');
if (!/^[A-Za-z0-9+/]+={0,2}$/.test(encoded) || encoded.length % 4 !== 0) throw new Error('Invalid keystore base64');
const key = Buffer.from(encoded, 'base64');
if (key.length < 100) throw new Error('Invalid upload keystore');
const directory = resolve(process.env.RUNNER_TEMP || '.ci-private', 'android-signing');
mkdirSync(directory, { recursive: true, mode: 0o700 });
const keyPath = join(directory, 'upload.jks');
writeFileSync(keyPath, key, { mode: 0o600 });
chmodSync(keyPath, 0o600);
const escape = value => value.replace(/\\/g, '\\\\').replace(/\r/g, '\\r').replace(/\n/g, '\\n').replace(/\t/g, '\\t').replace(/([ :=#!])/g, '\\$1');
const properties = { storeFile: keyPath, storePassword: process.env.ANDROID_KEYSTORE_PASSWORD, keyAlias: process.env.ANDROID_KEY_ALIAS, keyPassword: process.env.ANDROID_KEY_PASSWORD };
writeFileSync('android/key.properties', Object.entries(properties).map(([key, value]) => `${key}=${escape(value)}`).join('\n') + '\n', { mode: 0o600 });
console.log('Upload signing configured.');
