// Run in a disposable checkout. Save the exact five revisions in the job log.
import { execFileSync } from 'node:child_process';
import fs from 'node:fs';

const file = new URL('../upstream.json', import.meta.url);
const pins = JSON.parse(fs.readFileSync(file, 'utf8'));
for (const [name, pin] of Object.entries(pins)) {
  const ref = execFileSync('git', ['ls-remote', '--exit-code', pin.url, 'refs/heads/main'], { encoding: 'utf8' });
  const sha = ref.split(/\s/)[0];
  if (!/^[0-9a-f]{40}$/.test(sha)) throw new Error('Invalid revision for ' + name);
  console.log(name, pin.commit, '->', sha);
  pin.commit = sha;
}
fs.writeFileSync(file, JSON.stringify(pins, null, 2) + '\n');
