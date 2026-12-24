// Screen templates for the direction mockups. Each returns the same markup for every
// direction; the looks come from mock.css (.d-a / .d-b / .d-c).

const ICONS = {
  home: '<path d="M4 11 12 4l8 7v8a1 1 0 0 1-1 1h-4v-6H9v6H5a1 1 0 0 1-1-1z"/>',
  dash: '<rect x="3" y="3" width="7" height="9" rx="1.5"/><rect x="14" y="3" width="7" height="5" rx="1.5"/><rect x="14" y="12" width="7" height="9" rx="1.5"/><rect x="3" y="16" width="7" height="5" rx="1.5"/>',
  building: '<rect x="4" y="3" width="16" height="18" rx="2"/><path d="M9 21v-4h6v4M8.5 7.5h.01M12 7.5h.01M15.5 7.5h.01M8.5 11.5h.01M12 11.5h.01M15.5 11.5h.01"/>',
  receipt: '<path d="M5 3h14v18l-2.5-1.8L14 21l-2-1.8L10 21l-2.5-1.8L5 21z"/><path d="M9 8h6M9 12h6"/>',
  user: '<circle cx="12" cy="8" r="4"/><path d="M4 21a8 8 0 0 1 16 0"/>',
  userx: '<circle cx="10" cy="8" r="4"/><path d="M2 21a8 8 0 0 1 16 0M17 8h5"/>',
  history: '<path d="M3 12a9 9 0 1 0 3-6.7L3 8"/><path d="M3 3v5h5M12 7v5l3 2"/>',
  sliders: '<path d="M4 6h9M19 6h1M4 12h3M13 12h7M4 18h11M20 18h0"/><circle cx="16" cy="6" r="2.2"/><circle cx="10" cy="12" r="2.2"/><circle cx="17.5" cy="18" r="2.2"/>',
  info: '<circle cx="12" cy="12" r="9"/><path d="M12 11v5M12 7.8h.01"/>',
  search: '<circle cx="11" cy="11" r="7"/><path d="m20 20-3.6-3.6"/>',
  plus: '<path d="M12 5v14M5 12h14"/>',
  right: '<path d="m9 6 6 6-6 6"/>',
  left: '<path d="m15 6-6 6 6 6"/>',
  more: '<circle cx="5" cy="12" r="1.2"/><circle cx="12" cy="12" r="1.2"/><circle cx="19" cy="12" r="1.2"/>',
  check: '<path d="m5 12.5 4.5 4.5L19 7"/>',
  panel: '<rect x="3" y="4" width="18" height="16" rx="2"/><path d="M9 4v16"/>',
  menu: '<path d="M4 7h16M4 12h16M4 17h16"/>',
  alert: '<circle cx="12" cy="12" r="9"/><path d="M12 7.5v5.5M12 16.2h.01"/>',
  inbox: '<path d="M3 13h5l1.5 3h5L16 13h5"/><path d="M5.5 5h13L21 13v5a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1v-5z"/>',
  music: '<path d="M9 18V5l11-2v13"/><circle cx="6" cy="18" r="3"/><circle cx="17" cy="16" r="3"/>',
  tag: '<path d="M3 12V4a1 1 0 0 1 1-1h8l9 9-9 9z"/><path d="M7.5 7.5h.01"/>',
  listmusic: '<path d="M4 6h11M4 11h11M4 16h6"/><path d="M15 18V9l5-1.5"/><circle cx="13" cy="18" r="2"/>',
  queue: '<path d="M4 6h16M4 11h16M4 16h9"/><path d="m16 14.5 4.5 2.7-4.5 2.8z" fill="currentColor"/>',
  folder: '<path d="M3 6a1 1 0 0 1 1-1h5l2 2.5h9a1 1 0 0 1 1 1V18a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1z"/>',
  gear: '<circle cx="12" cy="12" r="3"/><path d="M12 2.8v2.4M12 18.8v2.4M2.8 12h2.4M18.8 12h2.4M5.5 5.5l1.7 1.7M16.8 16.8l1.7 1.7M5.5 18.5l1.7-1.7M16.8 7.2l1.7-1.7"/>',
  grid: '<rect x="4" y="4" width="6.5" height="6.5" rx="1"/><rect x="13.5" y="4" width="6.5" height="6.5" rx="1"/><rect x="4" y="13.5" width="6.5" height="6.5" rx="1"/><rect x="13.5" y="13.5" width="6.5" height="6.5" rx="1"/>',
  rows: '<path d="M4 6h16M4 12h16M4 18h16"/>',
  play: '<path d="M7 4.5v15l13-7.5z" fill="currentColor" stroke-linejoin="round"/>',
  pause: '<path d="M8 5v14M16 5v14" stroke-width="3"/>',
  next: '<path d="M5 5v14l11-7z" fill="currentColor"/><path d="M19 5v14"/>',
  prev: '<path d="M19 5v14L8 12z" fill="currentColor"/><path d="M5 5v14"/>',
  shuffle: '<path d="M3 7h3.5c3 0 5 10 9 10H21M3 17h3.5c1.2 0 2.2-1.300 3.200-3M15 7h6M13.300 9.300C13.900 8 14.400 7 15.500 7"/><path d="m18 4 3 3-3 3M18 14l3 3-3 3"/>',
  repeat: '<path d="M4 11V9a3 3 0 0 1 3-3h13M20 13v2a3 3 0 0 1-3 3H4"/><path d="m17 3 3 3-3 3M7 21l-3-3 3-3"/>',
  heart: '<path d="M12 20s-7.5-4.600-7.500-10.200A4.300 4.300 0 0 1 12 7.300a4.300 4.300 0 0 1 7.500 2.500C19.500 15.400 12 20 12 20z" fill="currentColor"/>',
  volume: '<path d="M4 9.500v5h3.500L12 18.500v-13L7.500 9.500z"/><path d="M15.500 9a4.200 4.200 0 0 1 0 6M18 6.500a8 8 0 0 1 0 11"/>',
  sun: '<circle cx="12" cy="12" r="4"/><path d="M12 2.500v2M12 19.500v2M2.500 12h2M19.500 12h2M5.300 5.300l1.400 1.400M17.300 17.300l1.400 1.400M5.300 18.700l1.400-1.400M17.300 6.700l1.400-1.400"/>',
  moon: '<path d="M20 14.500A8.500 8.500 0 0 1 9.500 4a8.500 8.500 0 1 0 10.500 10.500z"/>',
  monitor: '<rect x="3" y="4" width="18" height="12" rx="2"/><path d="M8 20h8M12 16v4"/>',
};
const ic = (n, cls = '') => `<svg class="ic ${cls}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round">${ICONS[n]}</svg>`;

const side = (letter, name, items, foot) => `
  <aside class="side">
    <div class="brand"><span class="logo">${letter}</span><span class="brand-name">${name}</span><span class="collapse">${ic('panel')}</span></div>
    <nav class="side-nav">${items.map(i => i.label ? `<div class="side-label">${i.label}</div>` :
      `<div class="nav-item${i.on ? ' on' : ''}">${ic(i.icon)}<span>${i.text}</span>${i.n ? `<span class="n">${i.n}</span>` : ''}</div>`).join('')}</nav>
    ${foot}
  </aside>`;
const bottom = items => `<nav class="bottom">${items.map(i => `<div class="bn${i.on ? ' on' : ''}">${ic(i.icon)}<span>${i.text}</span></div>`).join('')}</nav>`;
const userFoot = `<div class="side-foot"><span class="avatar">AR</span><div class="who"><b>Artur Rios</b><span>System Admin</span></div>${ic('more')}</div>`;

function heimdall() {
  const nav = [
    { label: 'Directory' },
    { icon: 'dash', text: 'Home' }, { icon: 'building', text: 'Scopes', on: 1, n: 23 }, { icon: 'receipt', text: 'Billing' }, { icon: 'user', text: 'Profile' },
    { label: 'Administration' },
    { icon: 'userx', text: 'Erasure requests', n: 2 }, { icon: 'history', text: 'Audit log' }, { icon: 'sliders', text: 'System settings' }, { icon: 'info', text: 'About' },
  ];
  const rows = [
    ['Alexandria', 'Personal library catalogue', 'On', 2, 'Active'],
    ['Cerberus', 'Encrypted vault', 'Off', 1, 'Active'],
    ['Fortuna', 'Personal finance', 'On', 3, 'Active'],
    ['Internal tools', 'Staff-only applications', 'Off', 2, 'Active'],
    ['Maestro', 'Agent workflows on the desktop', 'On', 1, 'Active'],
    ['Moneta sellers', 'Seller accounts for payments', 'On', 4, 'Active'],
    ['Mosaic', 'Notes, tasks and calendar', 'On', 2, 'Active'],
    ['Orpheus', 'Music player accounts', 'On', 1, 'Active'],
    ['Partners', 'External integrators', 'Off', 3, 'Active'],
    ['Sandbox', 'Integration testing', 'Off', 1, 'Deleted'],
    ['Staging', 'Pre-release checks', 'Off', 2, 'Active'],
    ['Support desk', 'Customer support staff', 'On', 2, 'Active'],
    ['Tech Craftsmen', 'Company site and tools', 'On', 1, 'Active'],
  ];
  return `<div class="app app-list">
    <div class="body">
      ${side('H', 'Heimdall', nav, userFoot)}
      <main class="main">
        <div class="mtop"><span class="burger">${ic('menu')}</span><span class="logo">H</span><span class="brand-name">Heimdall</span><span class="mtitle">Scopes</span><span class="sp"></span>${ic('search', 'msearch')}<span class="mplus">${ic('plus')}</span><span class="avatar">AR</span></div>
        <div class="col">
          <header class="head">
            <div class="head-t"><h1>Scopes</h1><p class="sub">23 scopes · 2 deleted</p></div>
            <button class="btn primary">${ic('plus')}New scope</button>
          </header>
          <div class="tools">
            <div class="search">${ic('search')}<span>Search by name</span><kbd>/</kbd></div>
            <label class="check"><i class="box"></i>Include deleted</label>
            <span class="sp"></span><span class="count">1–20 of 23</span>
          </div>
          <div class="table">
            <div class="tr th"><span>Name</span><span>Google Sign-In</span><span>Owners</span><span>State</span><span></span></div>
            ${rows.map((r, i) => `<div class="tr${i === 2 ? ' hov sel' : ''}">
              <div class="c-name"><b>${r[0]}</b><span>${r[1]}</span><span class="meta" style="display:none">Google Sign-In ${r[2].toLowerCase()} · ${r[3]} owner${r[3] > 1 ? 's' : ''}</span></div>
              <span class="c-g">${r[2]}</span><span class="c-o num">${r[3]}</span>
              <span class="state${r[4] === 'Deleted' ? ' del' : ''}"><i></i>${r[4]}</span>
              <span class="go">${ic('right')}</span></div>`).join('')}
          </div>
          <div class="pager"><span>1–20 of 23</span><span class="sp"></span><button class="btn secondary sq">${ic('left')}</button><span class="pg">Page 1 of 2</span><button class="btn secondary sq">${ic('right')}</button></div>
        </div>
        <div class="status"><span><i></i>API healthy</span><span>23 scopes · 2 deleted</span><span class="sp"></span><span>heimdall-ui 5.0.0</span></div>
        <button class="fab">${ic('plus')}<span>New scope</span></button>
      </main>
    </div>
    ${bottom([{ icon: 'dash', text: 'Home' }, { icon: 'building', text: 'Scopes', on: 1 }, { icon: 'receipt', text: 'Billing' }, { icon: 'user', text: 'Profile' }, { icon: 'more', text: 'More' }])}
  </div>`;
}

const COVERS = [
  ['#e4572e', '#f2b134'], ['#1f2a44', '#4fb3a9'], ['#5a47c8', '#f58ca5'], ['#14704a', '#d9e86b'], ['#2b2b2b', '#b3b3b3'], ['#b0264a', '#ffb37a'],
  ['#0f4c81', '#7db3f5'], ['#6b3fa0', '#2bd1c9'], ['#8a5300', '#f6e27a'], ['#243b2f', '#9fd6a3'], ['#3a1c40', '#e08ad6'], ['#12343b', '#e1b382'],
  ['#7a1f1f', '#f0a36b'], ['#274060', '#c8d6e5'], ['#33312e', '#d8c8a8'], ['#145da0', '#b1d4e0'],
];
const cover = i => `linear-gradient(${35 + i * 47}deg, ${COVERS[i % 16][0]}, ${COVERS[i % 16][1]})`;

function orpheus() {
  const nav = [{ icon: 'music', text: 'Music', on: 1 }, { icon: 'tag', text: 'Genres' }, { icon: 'listmusic', text: 'Playlists' }, { icon: 'queue', text: 'Queue' }, { icon: 'folder', text: 'Folders' }];
  const albums = [
    ['Noites de Verão', 'Lua Clara'], ['Blue Hours', 'The Meridian Trio'], ['Paper Lanterns', 'Ines Vale'], ['Estrada Real', 'Os Tropeiros'],
    ['Monochrome', 'Ada North'], ['Maré Alta', 'Rosa do Mar'], ['Cold Harbour', 'Field Notes'], ['Tangerine Sky', 'Milo Arden'],
    ['Sertão Elétrico', 'Banda Cariri'], ['Evergreen', 'Hollow Pines'], ['Violeta', 'Clara Nunes Quartet'], ['Longitude', 'North & Sable'],
    ['Brasa', 'Trio Candeia'], ['Glass Rivers', 'Ada North'], ['Old Maps', 'The Cartographers'], ['Azul', 'Lua Clara'],
    ['Night Ferry', 'Field Notes'], ['Jardim', 'Ines Vale'], ['Small Hours', 'Milo Arden'], ['Cobalto', 'Banda Cariri'],
    ['Winter Light', 'Hollow Pines'], ['Sol Maior', 'Trio Candeia'], ['Harbour Songs', 'North & Sable'], ['Ponte', 'Os Tropeiros'],
  ];
  const tools = `<div class="tools">
      <div class="seg"><span>Artists</span><span class="on">Albums</span><span>Songs</span></div>
      <span class="sp"></span>
      <div class="seg"><span>${ic('rows')}List</span><span class="on">${ic('grid')}Grid</span></div>
    </div>`;
  return `<div class="app app-music">
    <div class="body">
      ${side('O', 'Orpheus', nav, '')}
      <main class="main">
        <div class="mtop"><span class="burger">${ic('menu')}</span><span class="logo">O</span><span class="brand-name">Orpheus</span><span class="mtitle">Albums</span><span class="sp"></span>${ic('search', 'msearch')}${ic('sliders', 'msearch')}</div>
        <div class="col">
          <div class="topbar"><div class="search">${ic('search')}<span>Search the library</span></div><span class="sp"></span>${ic('sliders')}</div>
          <header class="head">
            <div class="head-t"><h1>Albums</h1><p class="sub">148 albums · 1,932 tracks</p></div>
            <div class="search">${ic('search')}<span>Search the library</span><kbd>/</kbd></div>
          </header>
          ${tools}
          <div class="grid">${albums.map((a, i) => `<div class="sleeve"><div class="cover" style="background:${cover(i)}">${i === 1 ? `<div class="hoverplay">${ic('play')}</div>` : ''}</div><b>${a[0]}</b><span>${a[1]}</span></div>`).join('')}</div>
        </div>
      </main>
    </div>
    <div class="playbar">
      <div class="pb-now"><div class="cover" style="background:${cover(5)}"></div><div><b>Farol</b><span>Rosa do Mar · Maré Alta</span></div>${ic('heart')}</div>
      <div class="pb-ctl">
        <div class="pb-btns">${ic('shuffle', 'on')}${ic('prev')}<span class="play">${ic('pause')}</span>${ic('next')}${ic('repeat')}</div>
        <div class="pb-prog"><span>1:42</span><div class="bar"><i style="width:42%"></i></div><span>4:05</span></div>
      </div>
      <div class="pb-right">${ic('queue')}${ic('volume')}<div class="bar"><i style="width:70%"></i></div><span class="mplay">${ic('pause')}</span></div>
      <div class="mprog"><i></i></div>
    </div>
    ${bottom(nav)}
  </div>`;
}

function components() {
  return `<div class="sheet">
    <div class="stack">
      <div><h4>Buttons</h4><div class="rowx">
        <button class="btn primary">${ic('plus')}New scope</button><button class="btn secondary">Cancel</button><button class="btn text">Clear filters</button><button class="btn danger">Delete</button><button class="btn off">Save</button></div></div>
      <div><h4>Theme setting</h4><div class="rowx"><div class="seg"><span class="on">${ic('monitor')}System</span><span>${ic('sun')}Light</span><span>${ic('moon')}Dark</span></div></div></div>
      <div><h4>Status</h4><div class="rowx"><span class="badge ok"><i></i>Active</span><span class="badge warn"><i></i>Pending</span><span class="badge err"><i></i>Deleted</span><span class="badge info"><i></i>Invited</span></div></div>
      <div><h4>Toast</h4><div class="toast">${ic('check')}Scope created<b>View</b></div></div>
      <div><h4>Error with retry</h4><div class="errbar">${ic('alert')}Couldn't load the scopes.<b>Try again</b></div></div>
    </div>
    <div class="stack">
      <div><h4>Form</h4><div class="stack">
        <div class="field"><label>Name</label><div class="input focus">Fortuna<span class="caret"></span></div><span class="hint">Shown to the people who sign in.</span></div>
        <div class="field"><label>Description</label><div class="input"><span class="ph">What is this scope for?</span></div></div>
        <div class="field"><label>Owner email</label><div class="input error">artur@</div><span class="hint err">${ic('alert')}Enter a complete email address.</span></div>
        <div class="rowx" style="justify-content:space-between"><label class="check"><i class="box on">${ic('check')}</i>Allow Google Sign-In</label><span class="switch"></span></div>
      </div></div>
    </div>
    <div class="stack">
      <div><h4>Dialog</h4><div class="dialog"><h5>Delete Sandbox?</h5><p>Its persons and applications stop signing in. You can restore the scope for 30 days.</p><div class="rowx"><button class="btn secondary">Cancel</button><button class="btn danger">Delete</button></div></div></div>
      <div><h4>Empty state</h4><div class="empty"><span class="em-ic">${ic('inbox')}</span><b>No scopes yet</b><p>A scope holds the persons and applications of one product.</p><button class="btn primary">${ic('plus')}New scope</button></div></div>
      <div><h4>Loading</h4><div class="skel"><i style="width:70%"></i><i style="width:92%"></i><i style="width:55%"></i></div></div>
    </div>
  </div>`;
}

window.SCREENS = { heimdall, orpheus, components };
