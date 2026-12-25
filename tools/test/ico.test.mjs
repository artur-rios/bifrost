import { test } from 'node:test';
import assert from 'node:assert/strict';
import { encodeIco } from '../lib/ico.mjs';

const blank = (size) => ({ size, rgba: Buffer.alloc(size * size * 4), png: Buffer.from('png') });

test('given three images, when an ico is encoded, then its header counts three and each entry points inside the file', () => {
  const ico = encodeIco([blank(16), blank(32), blank(256)]);
  assert.deepEqual([...ico.subarray(0, 6)], [0, 0, 1, 0, 3, 0]);
  for (let i = 0; i < 3; i++) {
    const size = ico.readUInt32LE(6 + 16 * i + 8);
    const offset = ico.readUInt32LE(6 + 16 * i + 12);
    assert.ok(offset >= 6 + 48 && offset + size <= ico.length, `entry ${i}`);
  }
});

test('given a 256 image, when encoded, then its entry holds a png and its width byte is 0', () => {
  const ico = encodeIco([blank(256)]);
  assert.equal(ico[6], 0);
  assert.equal(ico[7], 0);
  const size = ico.readUInt32LE(14);
  const offset = ico.readUInt32LE(18);
  assert.equal(ico.subarray(offset, offset + size).toString(), 'png');
});

test('given a 16 image with one opaque red pixel, when encoded, then that pixel is stored bottom-up as BGRA', () => {
  const image = blank(16);
  image.rgba.set([255, 0, 0, 255], (0 * 16 + 2) * 4); // top row, third pixel
  const ico = encodeIco([image]);
  const offset = ico.readUInt32LE(18);
  assert.equal(ico.readUInt32LE(offset + 8), 32); // bitmap height counts the AND mask
  const at = offset + 40 + (15 * 16 + 2) * 4; // the last stored row is the top row
  assert.deepEqual([...ico.subarray(at, at + 4)], [0, 0, 255, 255]);
  const mask = offset + 40 + 16 * 16 * 4;
  assert.equal(ico[mask + 15 * 4] & 0x20, 0, 'the opaque pixel is not masked out');
  assert.equal(ico[mask + 15 * 4] & 0x80, 0x80, 'a transparent pixel is masked out');
});

test('given invalid input, when encoded, then an error names the problem', () => {
  assert.throws(() => encodeIco([]), /at least one image/);
  assert.throws(() => encodeIco([blank(0)]), /size must be an integer from 1 to 256/);
  assert.throws(() => encodeIco([blank(257)]), /size must be an integer from 1 to 256/);
  assert.throws(() => encodeIco([{ size: 16, rgba: Buffer.alloc(10) }]), /rgba must be 1024 bytes/);
  assert.throws(() => encodeIco([{ size: 256, rgba: Buffer.alloc(0) }]), /needs its png/);
});
