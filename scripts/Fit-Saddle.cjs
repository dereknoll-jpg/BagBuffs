// Bake each occupied shape from the approved 4 x 2 leatherwork. Keep the rivets
// at item scale and crop or mirror the straight sections and lining between them.
const fs = require('node:fs');
const path = require('node:path');
const media = path.join(__dirname, '..', 'BagBuffs', 'Media');
const master = fs.readFileSync(path.join(media, 'BagSkin4x2.tga'));
const sourceWidth = master.readUInt16LE(12);
const sourceHeight = master.readUInt16LE(14);

function sampleAxis(pixels, length, reference, start, end, sourcePixels, cropLining = true) {
  const middle = reference - start - end;
  const span = length - start - end;
  const repeats = Math.max(1, 2 * Math.floor(span / middle / 2) + 1);
  return Array.from({ length: pixels }, (_, i) => {
    const position = (i + 0.5) * length / pixels;
    let sample;
    if (position < start) {
      sample = position;
    } else if (position >= length - end) {
      sample = reference - (length - position);
    } else if (span < middle) {
      sample = cropLining ? position + (middle - span) / 2
        : start + (position - start) / span * middle;
    } else {
      const phase = (position - start) / span * repeats;
      const fraction = phase - Math.floor(phase);
      sample = start + middle * (Math.floor(phase) % 2 ? 1 - fraction : fraction);
    }
    const offset = Math.max(0, Math.min(sourcePixels - 1, sample / reference * sourcePixels - 0.5));
    return [Math.floor(offset), Math.min(sourcePixels - 1, Math.ceil(offset)), offset % 1];
  });
}

function fit(name, width, height, pixelsX, pixelsY) {
  const bytes = Buffer.alloc(18 + 4 * pixelsX * pixelsY);
  master.copy(bytes, 0, 0, 18);
  bytes.writeUInt16LE(pixelsX, 12);
  bytes.writeUInt16LE(pixelsY, 14);
  const xs = sampleAxis(pixelsX, width, 150, 15, 15, sourceWidth);
  const ys = sampleAxis(pixelsY, height, 86, 23, 15, sourceHeight);
  const seamX = sampleAxis(pixelsX, width, 150, 15, 15, sourceWidth, false);
  const seamY = sampleAxis(pixelsY, height, 86, 23, 15, sourceHeight, false);
  let dest = 18;
  for (let y = 0; y < pixelsY; y++) {
    const v = (y + 0.5) * height / pixelsY;
    const horizontal = v < 14 || v > height - 7 ? seamX : xs;
    for (let x = 0; x < pixelsX; x++) {
      const u = (x + 0.5) * width / pixelsX;
      const [y0, y1, fy] = (u < 5 || u > width - 5 ? seamY : ys)[y];
      const [x0, x1, fx] = horizontal[x];
      for (let channel = 0; channel < 4; channel++) {
        const base = 18 + channel;
        const top = master[base + 4 * (y0 * sourceWidth + x0)] * (1 - fx)
          + master[base + 4 * (y0 * sourceWidth + x1)] * fx;
        const bottom = master[base + 4 * (y1 * sourceWidth + x0)] * (1 - fx)
          + master[base + 4 * (y1 * sourceWidth + x1)] * fx;
        bytes[dest++] = Math.round(top * (1 - fy) + bottom * fy);
      }
    }
  }
  fs.writeFileSync(path.join(media, name + '.tga'), bytes);
}

const textureSize = units => 2 ** Math.round(Math.log2(2 * units));
for (let cols = 1; cols <= 8; cols++) {
  for (let rows = 1; rows <= 8; rows++) {
    if (cols === 4 && rows === 2) continue;
    const width = 36 * cols - 4 + 10;
    const height = 36 * rows - 4 + 18;
    fit('BagSkin' + cols + 'x' + rows, width, height, textureSize(width), textureSize(height));
  }
}
fit('SettingsLeather', 554, 432, 1024, 512);
