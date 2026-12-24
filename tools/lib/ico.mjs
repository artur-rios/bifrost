// Windows .ico: entries under 256 are 32-bit BGRA bitmaps with an AND mask,
// the 256 entry is a PNG.
export function encodeIco(images) {
  if (!Array.isArray(images) || images.length === 0) throw new Error('ico needs at least one image');
  if (images.length > 0xffff) throw new Error('ico holds at most 65535 images');
  const parts = images.map((image, i) => {
    const { size, rgba, png } = image ?? {};
    if (!Number.isInteger(size) || size < 1 || size > 256) throw new Error(`ico image ${i}: size must be an integer from 1 to 256, got ${size}`);
    if (size === 256) {
      if (!Buffer.isBuffer(png) || png.length === 0) throw new Error(`ico image ${i}: the 256 entry needs its png`);
      return { size, data: png };
    }
    if (!Buffer.isBuffer(rgba) || rgba.length !== size * size * 4) {
      throw new Error(`ico image ${i}: rgba must be ${size * size * 4} bytes for size ${size}, got ${rgba?.length}`);
    }
    return { size, data: bitmap(size, rgba) };
  });

  const header = Buffer.alloc(6 + 16 * parts.length);
  header.writeUInt16LE(0, 0);
  header.writeUInt16LE(1, 2);
  header.writeUInt16LE(parts.length, 4);
  let offset = header.length;
  parts.forEach(({ size, data }, i) => {
    const at = 6 + 16 * i;
    header[at] = size === 256 ? 0 : size;
    header[at + 1] = size === 256 ? 0 : size;
    header.writeUInt16LE(1, at + 4); // planes
    header.writeUInt16LE(32, at + 6); // bits per pixel
    header.writeUInt32LE(data.length, at + 8);
    header.writeUInt32LE(offset, at + 12);
    offset += data.length;
  });
  return Buffer.concat([header, ...parts.map((p) => p.data)]);
}

function bitmap(size, rgba) {
  const info = Buffer.alloc(40);
  info.writeUInt32LE(40, 0);
  info.writeInt32LE(size, 4);
  info.writeInt32LE(size * 2, 8); // height counts the AND mask too
  info.writeUInt16LE(1, 12);
  info.writeUInt16LE(32, 14);
  const pixels = Buffer.alloc(size * size * 4);
  const maskRow = Math.ceil(size / 32) * 4;
  const mask = Buffer.alloc(maskRow * size);
  for (let y = 0; y < size; y++) {
    const row = size - 1 - y; // bottom-up
    for (let x = 0; x < size; x++) {
      const from = (y * size + x) * 4;
      const to = (row * size + x) * 4;
      pixels[to] = rgba[from + 2];
      pixels[to + 1] = rgba[from + 1];
      pixels[to + 2] = rgba[from];
      pixels[to + 3] = rgba[from + 3];
      if (rgba[from + 3] === 0) mask[row * maskRow + (x >> 3)] |= 0x80 >> (x & 7);
    }
  }
  return Buffer.concat([info, pixels, mask]);
}
