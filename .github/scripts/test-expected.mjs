#!/usr/bin/env node
/*
 * test-expected - the expected files of the unit tests, test/<topic>.<ext>,
 * into the test class of the sample zabaputil_cl_util_smp_<topic>.
 *
 * An ABAP unit test cannot read a file of the repository - on an SAP system
 * abapGit installs src/ only. So an expected file lives in test/, where a
 * person reads it and a diff shows what changed, and this script writes it
 * into the method expected( ) of the local test class, between the lines
 * `" BEGIN GENERATED` and `" END GENERATED`. Taken over from abap-chart.
 *
 *   node .github/scripts/test-expected.mjs           write the blocks
 *   node .github/scripts/test-expected.mjs --check   exit 1 when a block and
 *                                                    its file differ
 *
 * npm test runs the check. When a sample changes its file on purpose: write
 * the file anew (.github/scripts/samples-write.mjs), look at it, copy it to
 * test/, then run `npm run expected`.
 */
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..', '..');
const DIR = path.join(ROOT, 'test');
const check = process.argv.includes('--check');

// a line of the file as ABAP: backtick literals of at most 120 characters
// (the 7.02 editor cuts a source line of more than 255), a line feed at the end
function statements(line, first) {
  const pieces = line.match(/.{1,120}/gsu) ?? [''];
  return pieces.map((piece, i) => {
    const literal = '`' + piece.replaceAll('`', '``') + '`';
    const lf = i === pieces.length - 1 ? ' && |\\n|' : '';
    const target = first && i === 0 ? '' : 'result && ';
    return `    result = ${target}${literal}${lf}.`;
  });
}

const files = fs.existsSync(DIR) ? fs.readdirSync(DIR).filter((f) => /^[a-z0-9_]+\.[a-z]+$/.test(f)).sort() : [];
let differ = 0;
for (const file of files) {
  const topic = file.slice(0, file.indexOf('.'));
  const testclass = path.join(ROOT, 'src', `zabaputil_cl_util_smp_${topic}.clas.testclasses.abap`);
  if (!fs.existsSync(testclass)) throw new Error(`test-expected: ${file} has no sample ${topic}`);
  const text = fs.readFileSync(path.join(DIR, file), 'utf8');
  if (!text.endsWith('\n')) throw new Error(`test-expected: ${file} has no line feed at the end`);
  const block = [`    " BEGIN GENERATED - npm run expected writes this from test/${file}`];
  text.slice(0, -1).split('\n').forEach((line, i) => block.push(...statements(line, i === 0)));
  block.push('    " END GENERATED');
  const source = fs.readFileSync(testclass, 'utf8');
  const m = /^    " BEGIN GENERATED[^\n]*\n[\s\S]*?^    " END GENERATED$/m.exec(source);
  if (!m) throw new Error(`test-expected: no generated block in ${path.basename(testclass)}`);
  const next = source.slice(0, m.index) + block.join('\n') + source.slice(m.index + m[0].length);
  if (next === source) continue;
  differ++;
  if (check) console.error(`test-expected: ${path.basename(testclass)} and test/${file} differ - run npm run expected`);
  else fs.writeFileSync(testclass, next);
}
if (check && differ) process.exit(1);
console.log(`test-expected: ${files.length} files${check ? ', in sync' : `, ${differ} written into their test class`}`);
