#!/usr/bin/env node
/*
 * upstream - the libraries the samples need, at the commits of
 * .github/upstream.json, checked out into node/upstream/<name>.
 *
 * The lints resolve the libraries from their main (abaplint.jsonc) and from
 * their branch 702 (.github/abaplint/abap_702.jsonc); the unit tests take them
 * at a pinned commit, so that a change in a library does not turn the tests
 * of this repository red over night. `npm run auto_transpile` runs this
 * script and copies the classes of every library - without their unit
 * tests - beside src/ before it transpiles.
 *
 *   node .github/scripts/upstream.mjs           check out what is missing or moved
 *   node .github/scripts/upstream.mjs --copy <folder>
 *                                               and copy the classes into <folder>
 *
 * To move a library: change its commit in .github/upstream.json, run
 * `npm test`, and say in the change what the library has more.
 */
import fs from 'node:fs';
import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..', '..');
const BASE = path.join(ROOT, 'node', 'upstream');
const manifest = JSON.parse(fs.readFileSync(path.join(ROOT, '.github', 'upstream.json'), 'utf8'));

const git = (cwd, ...args) => execFileSync('git', args, { cwd, encoding: 'utf8', stdio: ['ignore', 'pipe', 'inherit'] }).trim();

for (const [name, { url, commit }] of Object.entries(manifest)) {
  if (!/^[0-9a-f]{40}$/.test(commit)) throw new Error(`upstream: ${name} has no full commit sha`);
  const dir = path.join(BASE, name);
  if (fs.existsSync(path.join(dir, '.git')) && git(dir, 'rev-parse', 'HEAD') === commit) {
    continue;
  }
  fs.rmSync(dir, { recursive: true, force: true });
  fs.mkdirSync(dir, { recursive: true });
  git(dir, 'init', '-q');
  git(dir, 'remote', 'add', 'origin', url);
  // a network hiccup is not a red test: try three times
  for (let attempt = 1; ; attempt++) {
    try {
      git(dir, 'fetch', '-q', '--depth', '1', 'origin', commit);
      break;
    } catch (error) {
      if (attempt === 3) throw error;
    }
  }
  git(dir, 'checkout', '-q', 'FETCH_HEAD');
  console.log(`upstream: ${name} at ${commit.slice(0, 7)}`);
}

const copy = process.argv.indexOf('--copy');
if (copy > 0) {
  const target = path.resolve(process.argv[copy + 1]);
  fs.mkdirSync(target, { recursive: true });
  let count = 0;
  for (const name of Object.keys(manifest)) {
    const src = path.join(BASE, name, 'src');
    for (const file of fs.readdirSync(src)) {
      // the classes, not their tests and not the package of the library
      if (file.includes('.testclasses.') || file.endsWith('.devc.xml')) continue;
      if (fs.existsSync(path.join(target, file))) throw new Error(`upstream: ${file} is there twice`);
      fs.copyFileSync(path.join(src, file), path.join(target, file));
      count++;
    }
  }
  console.log(`upstream: ${count} files of ${Object.keys(manifest).length} libraries copied`);
}
