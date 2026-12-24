// Mockup tokens for the three visual directions. One source: the CSS variables
// and the contrast report are both generated from this file by build.mjs.

export const directions = {
  a: {
    name: 'Stage',
    light: {
      gap: '#ececec', bg: '#ffffff', side: '#ffffff', surface: '#ffffff', raised: '#f0f0f0',
      hover: '#f6f6f6', border: '#e2e2e2', fieldBd: '#858585', text: '#0a0a0a', muted: '#5c5c5c',
      toastBg: '#161616', toastFg: '#ffffff',
    },
    dark: {
      gap: '#000000', bg: '#121212', side: '#121212', surface: '#1b1b1b', raised: '#262626',
      hover: '#1c1c1c', border: '#2c2c2c', fieldBd: '#7c7c7c', text: '#ffffff', muted: '#b3b3b3',
      toastBg: '#ffffff', toastFg: '#0a0a0a',
    },
  },
  b: {
    name: 'Paper',
    light: {
      gap: '#faf9f5', bg: '#faf9f5', side: '#f3f1ea', surface: '#ffffff', raised: '#ebe8de',
      hover: '#f3f1ea', border: '#e2ded2', fieldBd: '#8c887d', text: '#1f1e1c', muted: '#625f57',
      toastBg: '#262624', toastFg: '#f3f1ea',
    },
    dark: {
      gap: '#262624', bg: '#262624', side: '#1f1e1d', surface: '#30302e', raised: '#3b3a37',
      hover: '#2d2d2b', border: '#434239', fieldBd: '#8d8a80', text: '#f3f1ea', muted: '#b8b5ab',
      toastBg: '#f3f1ea', toastFg: '#1f1e1c',
    },
  },
  c: {
    name: 'Workbench',
    light: {
      gap: '#ffffff', bg: '#ffffff', side: '#f5f6f8', surface: '#ffffff', raised: '#eceef1',
      hover: '#f2f4f6', border: '#dde1e6', fieldBd: '#808993', text: '#1a1d21', muted: '#565e68',
      toastBg: '#1d1f23', toastFg: '#e4e7eb',
    },
    dark: {
      gap: '#1d1f23', bg: '#1d1f23', side: '#16181b', surface: '#24272c', raised: '#2d3137',
      hover: '#23262b', border: '#31353c', fieldBd: '#7d8590', text: '#e4e7eb', muted: '#9da5af',
      toastBg: '#e4e7eb', toastFg: '#1a1d21',
    },
  },
};

// Semantic colours: the same in every direction, one value per theme.
export const semantic = {
  light: { ok: '#15754a', warn: '#855600', err: '#b3261e', info: '#1c5fa6', onErr: '#ffffff' },
  dark: { ok: '#4cc38a', warn: '#f0b54a', err: '#f28b82', info: '#7db3f5', onErr: '#1a0b0a' },
};

// Placeholder accents for the direction mockups (the real per-app accents come next).
export const accents = {
  blue: { light: '#1c5fa6', dark: '#7db3f5' },
  green: { light: '#14704a', dark: '#4cc38a' },
  violet: { light: '#5a47c8', dark: '#a99bf7' },
  amber: { light: '#8a5300', dark: '#f2b84b' },
  rose: { light: '#b0264a', dark: '#f58ca5' },
};
export const onAccent = { light: '#ffffff', dark: '#0b0b0b' };
