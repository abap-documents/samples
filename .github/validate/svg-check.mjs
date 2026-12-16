#!/usr/bin/env node
/*
 * svg-check - every SVG of a folder parsed as XML and drawn.
 *
 *   node .github/validate/svg-check.mjs <folder> --fonts <dir> [--pictures <dir>]
 *
 * Each <name>.svg is parsed by saxes, a strict XML parser - an error of
 * well-formedness fails, and so does a root that is no svg element of the
 * SVG namespace or has no viewBox - and drawn by resvg with the fonts of
 * <dir> only, at the width of its viewBox; a file resvg cannot draw, or
 * draws empty, fails too. With --pictures the drawing is written there as
 * <name>.png - the pictures of the README. Both tools are pinned in
 * .github/validate/package-lock.json; no rendering service is called.
 *
 * Before the files of the folder the check is given a broken SVG of its own
 * and has to reject it, so that a run cannot be green because the check
 * matched nothing. Taken over from the check of the label preview of
 * abap-label.
 */
import fs from 'node:fs';
import path from 'node:path';
import { SaxesParser } from 'saxes';
import { Resvg } from '@resvg/resvg-js';

const args = process.argv.slice(2);
const option = (name) => {
  const i = args.indexOf(name);
  return i >= 0 ? args[i + 1] : undefined;
};
const folder = args[0];
const fonts = option('--fonts');
const pictures = option('--pictures');
if (!folder || !fs.existsSync(folder) || !fonts) {
  console.error('usage: node .github/validate/svg-check.mjs <folder> --fonts <dir> [--pictures <dir>]');
  process.exit(2);
}
const fontFiles = fs.readdirSync(fonts).filter((f) => /\.(ttf|otf)$/i.test(f)).map((f) => path.join(fonts, f));
if (fontFiles.length === 0) {
  console.error(`svg-check: no font in ${fonts}`);
  process.exit(2);
}

// the errors of one SVG: empty when it is well-formed and drawn
function check(text) {
  const errors = [];
  const parser = new SaxesParser({ xmlns: true });
  parser.on('error', (e) => errors.push(`XML: ${e.message}`));
  let root = null;
  parser.on('opentag', (tag) => {
    if (root === null) root = tag;
  });
  try {
    parser.write(text).close();
  } catch (e) {
    errors.push(`XML: ${e.message}`);
  }
  if (errors.length) return { errors };
  if (!root || root.local !== 'svg' || root.uri !== 'http://www.w3.org/2000/svg') {
    return { errors: ['XML: the root is no svg element of the SVG namespace'] };
  }
  const width = Number(String(root.attributes.viewBox?.value ?? '').trim().split(/[\s,]+/)[2]);
  if (!(width > 0)) return { errors: ['SVG: no viewBox with a width'] };
  try {
    const resvg = new Resvg(text, {
      fitTo: { mode: 'width', value: Math.round(width) },
      background: 'white',
      font: { loadSystemFonts: false, fontFiles, defaultFontFamily: 'Liberation Sans' },
    });
    const image = resvg.render();
    if (image.width === 0 || image.height === 0) errors.push('resvg: an empty picture');
    return { errors, png: image.asPng(), width: image.width, height: image.height };
  } catch (e) {
    return { errors: [`resvg: ${e.message ?? e}`] };
  }
}

const broken = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 10 10"><rect width="10" height="10"></svg>\n';
if (check(broken).errors.length === 0) {
  console.error('svg-check: a broken SVG was not rejected - the check does not work');
  process.exit(1);
}
console.log('svg-check: the broken SVG of the check was rejected, as it should be');

const files = fs.readdirSync(folder).filter((f) => f.endsWith('.svg')).sort();
if (files.length === 0) {
  console.error(`svg-check: no SVG in ${folder}`);
  process.exit(1);
}
if (pictures) fs.mkdirSync(pictures, { recursive: true });
let failed = 0;
for (const file of files) {
  const result = check(fs.readFileSync(path.join(folder, file), 'utf8'));
  if (result.errors.length) {
    failed += 1;
    for (const error of result.errors) console.error(`FAIL ${file}: ${error}`);
    continue;
  }
  if (pictures) fs.writeFileSync(path.join(pictures, file.replace(/\.svg$/, '.png')), result.png);
  console.log(`svg-check: ${file} - well-formed, drawn ${result.width} x ${result.height}`);
}
console.log(`svg-check: ${files.length - failed} of ${files.length} files well-formed and drawn`);
process.exit(failed ? 1 : 0);
