#!/usr/bin/env node
/*
 * samples-write - the file of every sample, written with the transpiled
 * classes (run `npm run auto_transpile` first), for the workflow validate.
 *
 * A sample is a class zabaputil_cl_util_smp_<topic> under src/. Every public
 * static method of it that returns something and needs no parameter is
 * called: run( ) is the file of the sample, another method a second file
 * (ubl( ), preview( ), svg( )). What comes back as an xstring or a string is
 * written; anything else - the data class, a table of findings - is not a
 * file and is passed over. The name of a file is the topic, for a method
 * other than run( ) the topic and the method:
 *
 *   letter.pdf, einv.xml, einv-ubl.xml, label.zpl, label-preview.svg
 *
 * and its extension is what the content is: %PDF a PDF, a ZIP a DOCX, a
 * text with an svg element an SVG, other XML .xml, a program for a label
 * printer (^XA) .zpl, anything else .txt. Beside the files samples.json lists
 * them with their class, method and type. A sample added later is picked up
 * without a change here or in the workflow.
 *
 *   node .github/scripts/samples-write.mjs <folder>
 *
 * In a workflow it also writes `pdf=true`, `xml=true`, ... into
 * $GITHUB_OUTPUT, so that a check runs only when there is a file for it.
 */
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..', '..');
const PREFIX = 'zabaputil_cl_util_smp_';
// the data the samples share is no sample
const DATA = 'zabaputil_cl_util_smp_data.clas.abap';
const folder = process.argv[2];
if (!folder) {
  console.error('usage: node .github/scripts/samples-write.mjs <folder>');
  process.exit(2);
}
const output = path.join(ROOT, 'node', 'output');
if (!fs.existsSync(path.join(output, 'init.mjs'))) {
  console.error('samples-write: run npm run auto_transpile first');
  process.exit(2);
}

// the public static methods of a class that return something and need no
// parameter - read from the source, in the order they are declared
function methods(source) {
  const start = source.search(/^\s*PUBLIC SECTION\./im);
  const end = source.search(/^\s*(PROTECTED|PRIVATE) SECTION\.|^\s*ENDCLASS\./im);
  const section = source.slice(start, end)
    .split('\n')
    .map((line) => line.replace(/^\s*["*].*$/, '').replace(/".*$/, ''))
    .join('\n');
  const result = [];
  for (const m of section.matchAll(/CLASS-METHODS\s+(\w+)([^.]*)\./gi)) {
    const [, name, rest] = m;
    if (!/RETURNING/i.test(rest)) continue;
    const importing = /IMPORTING([\s\S]*?)(RETURNING|EXPORTING|CHANGING|RAISING|$)/i.exec(rest);
    if (importing) {
      // a parameter is a name followed by TYPE; it is optional with OPTIONAL or DEFAULT
      const params = importing[1].split(/\n/).map((l) => l.trim()).filter((l) => /\bTYPE\b/i.test(l));
      if (params.some((p) => !/\b(OPTIONAL|DEFAULT)\b/i.test(p))) continue;
    }
    result.push(name.toLowerCase());
  }
  return result;
}

function kind(bytes) {
  if (bytes.subarray(0, 5).toString('latin1') === '%PDF-') return 'pdf';
  if (bytes.subarray(0, 4).toString('latin1') === 'PK\x03\x04') return 'docx';
  const text = bytes.toString('utf8').replace(/^﻿/, '').trimStart();
  if (text.startsWith('^XA')) return 'zpl';
  if (text.startsWith('<')) return /<svg[\s>]/.test(text.slice(0, 2000)) ? 'svg' : 'xml';
  return 'txt';
}

const init = await import(pathToFileURL(path.join(output, 'init.mjs')).href);
await init.initializeABAP();

fs.mkdirSync(folder, { recursive: true });
const list = [];
const classes = fs.readdirSync(path.join(ROOT, 'src'))
  .filter((f) => f.startsWith(PREFIX) && f.endsWith('.clas.abap') && f !== DATA)
  .map((f) => f.slice(0, -'.clas.abap'.length))
  .sort();
for (const name of classes) {
  const source = fs.readFileSync(path.join(ROOT, 'src', `${name}.clas.abap`), 'utf8');
  const module = await import(pathToFileURL(path.join(output, 'project', `${name}.clas.mjs`)).href);
  const topic = name.slice(PREFIX.length);
  for (const method of methods(source)) {
    const value = await module[name][method]();
    let bytes;
    if (value instanceof abap.types.XString) bytes = Buffer.from(value.get(), 'hex');
    else if (value instanceof abap.types.String) bytes = Buffer.from(value.get(), 'utf8');
    else {
      console.log(`samples-write: ${name}=>${method}( ) returns no file - passed over`);
      continue;
    }
    const type = kind(bytes);
    const file = `${method === 'run' ? topic : `${topic}-${method}`}.${type}`;
    fs.writeFileSync(path.join(folder, file), bytes);
    list.push({ file, class: name, method, type });
    console.log(`samples-write: ${file} (${bytes.length} bytes) from ${name}=>${method}( )`);
  }
}
if (list.length === 0) {
  console.error('samples-write: no sample wrote a file');
  process.exit(1);
}
fs.writeFileSync(path.join(folder, 'samples.json'), `${JSON.stringify(list, null, 2)}\n`);
if (process.env.GITHUB_OUTPUT) {
  const types = [...new Set(list.map((f) => f.type))];
  fs.appendFileSync(process.env.GITHUB_OUTPUT, types.map((t) => `${t}=true\n`).join(''));
}
console.log(`samples-write: ${list.length} files in ${folder}`);
