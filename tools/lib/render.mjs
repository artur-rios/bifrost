import { Resvg } from '@resvg/resvg-js';

// Straight (non-premultiplied) RGBA from resvg's premultiplied pixels.
function straight(pixels) {
  const out = Buffer.from(pixels);
  for (let i = 0; i < out.length; i += 4) {
    const a = out[i + 3];
    if (a === 0 || a === 255) continue;
    for (let c = 0; c < 3; c++) out[i + c] = Math.min(255, Math.round((out[i + c] * 255) / a));
  }
  return out;
}

// Renders an SVG document at `size` pixels wide. No system fonts are read, so
// the output depends on the SVG alone.
export function renderPng(svg, size) {
  if (!Number.isInteger(size) || size < 1) throw new Error(`render size must be a positive integer, got ${size}`);
  const resvg = new Resvg(svg, {
    fitTo: { mode: 'width', value: size },
    font: { loadSystemFonts: false },
  });
  const image = resvg.render();
  return { png: Buffer.from(image.asPng()), rgba: straight(image.pixels), width: image.width, height: image.height };
}
