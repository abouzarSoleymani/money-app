#!/usr/bin/env node
/**
 * Masked Pixel Diff, Height Alignment & 50/50 Overlay Tool for Web RE & Parity Protocol (v2.2.0)
 * Fixes masked-pixel denominator calculation (divides by UNMASKED pixels, never full image),
 * supports optional `--align-height crop-min` for Stage 5 full-page comparisons (recording
 * height_delta_px honestly), writes highlighted diff PNG + optional 50/50 `--overlay-out` PNG,
 * and emits JSON compatible with `web-traceability-matrix.schema.json`.
 *
 * Usage:
 *   node scripts/web_visual_diff.mjs \
 *     --ref web-re-output/evidence/screenshots/reference/RTE-001/STATE-001.png \
 *     --target web-re-output/evidence/screenshots/target/RTE-001/STATE-001.png \
 *     --out web-re-output/evidence/visual-diffs/VCMP-001-diff.png \
 *     --overlay-out web-re-output/evidence/visual-diffs/VCMP-001-overlay.png \
 *     --max-diff-pct 1.5 \
 *     --align-height crop-min \
 *     --mask 0,0,1440,40
 */

import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import { PNG } from 'pngjs';
import pixelmatch from 'pixelmatch';

function parseArgs(argv) {
  const args = { masks: [], maxDiffPct: 1.5, threshold: 0.1, alignHeight: 'strict' };
  for (let i = 2; i < argv.length; i++) {
    const k = argv[i];
    if (k === '--ref') args.ref = argv[++i];
    else if (k === '--target') args.target = argv[++i];
    else if (k === '--out') args.out = argv[++i];
    else if (k === '--overlay-out') args.overlayOut = argv[++i];
    else if (k === '--max-diff-pct') args.maxDiffPct = Number(argv[++i]);
    else if (k === '--threshold') args.threshold = Number(argv[++i]);
    else if (k === '--align-height') args.alignHeight = argv[++i];
    else if (k === '--mask') args.masks.push(argv[++i]);
    else if (k === '--help' || k === '-h') args.help = true;
  }
  return args;
}

function cropTopHeight(src, newHeight) {
  if (src.height === newHeight) return src;
  const dst = new PNG({ width: src.width, height: newHeight });
  const rowBytes = src.width * 4;
  src.data.copy(dst.data, 0, 0, rowBytes * newHeight);
  return dst;
}

function applyMaskRect(png, activeMask, rect) {
  const [mx, my, mw, mh] = rect.split(',').map(Number);
  if ([mx, my, mw, mh].some(Number.isNaN) || mw <= 0 || mh <= 0) {
    throw new Error(`Invalid mask rectangle '${rect}'. Expected format: x,y,w,h with positive w,h`);
  }
  const xStart = Math.max(0, Math.floor(mx));
  const yStart = Math.max(0, Math.floor(my));
  const xEnd = Math.min(png.width, Math.ceil(mx + mw));
  const yEnd = Math.min(png.height, Math.ceil(my + mh));
  for (let y = yStart; y < yEnd; y++) {
    for (let x = xStart; x < xEnd; x++) {
      const pIdx = png.width * y + x;
      activeMask[pIdx] = 0;
      const idx = pIdx << 2;
      png.data[idx] = 0;
      png.data[idx + 1] = 0;
      png.data[idx + 2] = 0;
      png.data[idx + 3] = 255;
    }
  }
}

const args = parseArgs(process.argv);
if (args.help || !args.ref || !args.target) {
  console.log('Usage: node scripts/web_visual_diff.mjs --ref <ref.png> --target <tgt.png> [--out <diff.png>] [--overlay-out <overlay.png>] [--max-diff-pct 1.5] [--align-height strict|crop-min] [--mask x,y,w,h]');
  process.exit(args.help ? 0 : 1);
}

let refImg = PNG.sync.read(fs.readFileSync(args.ref));
let tgtImg = PNG.sync.read(fs.readFileSync(args.target));
const heightDeltaPx = Math.abs(refImg.height - tgtImg.height);

if (refImg.width !== tgtImg.width || (refImg.height !== tgtImg.height && args.alignHeight !== 'crop-min')) {
  console.log(JSON.stringify({
    status: 'FAIL',
    reason: 'DIMENSION_MISMATCH',
    hint: 'Ensure identical viewport width. If fullPage heights differ slightly during Stage 5 tuning, pass --align-height crop-min (width must still match).',
    reference_dimensions: `${refImg.width}x${refImg.height}`,
    target_dimensions: `${tgtImg.width}x${tgtImg.height}`,
    height_delta_px: heightDeltaPx,
  }, null, 2));
  process.exit(1);
}

if (refImg.height !== tgtImg.height && args.alignHeight === 'crop-min') {
  const minH = Math.min(refImg.height, tgtImg.height);
  refImg = cropTopHeight(refImg, minH);
  tgtImg = cropTopHeight(tgtImg, minH);
}

const totalPixels = refImg.width * refImg.height;
const activeMask = new Uint8Array(totalPixels);
activeMask.fill(1);

for (const m of args.masks) {
  applyMaskRect(refImg, activeMask, m);
  applyMaskRect(tgtImg, activeMask, m);
}

let unmaskedPixels = 0;
for (let i = 0; i < totalPixels; i++) {
  unmaskedPixels += activeMask[i];
}
if (unmaskedPixels === 0) {
  console.log(JSON.stringify({ status: 'FAIL', reason: 'ENTIRE_IMAGE_MASKED' }, null, 2));
  process.exit(1);
}

const diffImg = new PNG({ width: refImg.width, height: refImg.height });
const diffPixels = pixelmatch(refImg.data, tgtImg.data, diffImg.data, refImg.width, refImg.height, {
  threshold: args.threshold,
});

const pixelDiffPct = Number(((diffPixels / unmaskedPixels) * 100).toFixed(4));
let diffSha256 = null;
let overlaySha256 = null;

if (args.out) {
  fs.mkdirSync(path.dirname(args.out), { recursive: true });
  const buf = PNG.sync.write(diffImg);
  fs.writeFileSync(args.out, buf);
  diffSha256 = crypto.createHash('sha256').update(buf).digest('hex');
}

if (args.overlayOut) {
  fs.mkdirSync(path.dirname(args.overlayOut), { recursive: true });
  const ov = new PNG({ width: refImg.width, height: refImg.height });
  for (let i = 0; i < refImg.data.length; i += 4) {
    ov.data[i] = (refImg.data[i] + tgtImg.data[i]) >> 1;
    ov.data[i + 1] = (refImg.data[i + 1] + tgtImg.data[i + 1]) >> 1;
    ov.data[i + 2] = (refImg.data[i + 2] + tgtImg.data[i + 2]) >> 1;
    ov.data[i + 3] = 255;
  }
  const ovBuf = PNG.sync.write(ov);
  fs.writeFileSync(args.overlayOut, ovBuf);
  overlaySha256 = crypto.createHash('sha256').update(ovBuf).digest('hex');
}

const passed = pixelDiffPct <= args.maxDiffPct;
const result = {
  tool: 'web_visual_diff.mjs v2.2.0 (pixelmatch+pngjs)',
  dimensions_compared: `${refImg.width}x${refImg.height}`,
  height_delta_px: heightDeltaPx,
  total_pixels: totalPixels,
  unmasked_pixels: unmaskedPixels,
  diff_pixels: diffPixels,
  pixel_diff_pct: pixelDiffPct,
  max_diff_pct: args.maxDiffPct,
  masks_applied: args.masks,
  diff_out_path: args.out || null,
  diff_sha256: diffSha256,
  overlay_out_path: args.overlayOut || null,
  overlay_sha256: overlaySha256,
  status: passed ? 'PASS' : 'FAIL',
};

console.log(JSON.stringify(result, null, 2));
process.exit(passed ? 0 : 1);
