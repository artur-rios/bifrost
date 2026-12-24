// Main screens of the other seven apps in the Stage direction. Uses ic(), side(), bottom()
// and cover() from screens.js. Labels are the apps' own; figures and names are sample data.
Object.assign(ICONS, {
  bank: '<path d="M3 10 12 4l9 6M5 10v8M9.500 10v8M14.500 10v8M19 10v8M3 20h18"/>',
  cardi: '<rect x="3" y="5" width="18" height="14" rx="2.500"/><path d="M3 10h18M7 15h3"/>',
  trend: '<path d="m3 17 6-6 4 4 8-8"/><path d="M15 7h6v6"/>',
  repeat2: '<path d="M4 11V9a3 3 0 0 1 3-3h13M20 13v2a3 3 0 0 1-3 3H4"/><path d="m17 3 3 3-3 3M7 21l-3-3 3-3"/>',
  pie: '<path d="M12 3a9 9 0 1 0 9 9h-9z"/><path d="M15 3.500A9 9 0 0 1 20.500 9H15z"/>',
  flag: '<path d="M5 21V4M5 4h11l-2 4 2 4H5"/>',
  shapes: '<circle cx="7.500" cy="7.500" r="3.500"/><rect x="13" y="13" width="7" height="7" rx="1"/><path d="M17 4l3.500 6h-7z"/>',
  label: '<path d="M3 12V5a1 1 0 0 1 1-1h7l9 9-8 8z"/><path d="M7.500 8.500h.01"/>',
  upload: '<path d="M12 16V4M7 9l5-5 5 5M4 20h16"/>',
  link: '<path d="M10 14a4 4 0 0 0 5.700 0l3-3a4 4 0 0 0-5.700-5.700l-1 1M14 10a4 4 0 0 0-5.700 0l-3 3a4 4 0 0 0 5.700 5.700l1-1"/>',
  trash: '<path d="M4 7h16M9 7V4h6v3M6 7l1 13h10l1-13M10 11v5M14 11v5"/>',
  shield: '<path d="M12 3 4 6v6c0 5 3.500 8 8 9 4.500-1 8-4 8-9V6z"/>',
  bookmark: '<path d="M6 4h12v17l-6-4-6 4z"/>',
  book: '<path d="M12 6C10 4.500 6 4.500 3 5.500v13c3-1 7-1 9 .5 2-1.500 6-1.500 9-.5v-13c-3-1-7-1-9 .5zM12 6v13"/>',
  film: '<rect x="3" y="4" width="18" height="16" rx="2"/><path d="M8 4v16M16 4v16M3 9h5M3 15h5M16 9h5M16 15h5"/>',
  note: '<path d="M6 3h9l4 4v14H6z"/><path d="M14 3v5h5M9 13h6M9 17h4"/>',
  image: '<rect x="3" y="4" width="18" height="16" rx="2"/><circle cx="9" cy="10" r="2"/><path d="m4 18 5-4 4 3 3-2 4 3"/>',
  globe: '<circle cx="12" cy="12" r="9"/><path d="M3 12h18M12 3c3 3 3 15 0 18M12 3c-3 3-3 15 0 18"/>',
  comic: '<path d="M4 5h16v11H10l-4 4v-4H4z"/>',
  down: '<path d="m6 9 6 6 6-6"/>',
  star: '<path d="m12 3 2.700 5.600 6.100.9-4.400 4.300 1 6.100-5.400-2.900-5.400 2.900 1-6.100L3.200 9.500l6.100-.9z"/>',
  braces: '<path d="M8 4c-2 0-3 1-3 3v2c0 1.500-1 3-2 3 1 0 2 1.500 2 3v2c0 2 1 3 3 3M16 4c2 0 3 1 3 3v2c0 1.500 1 3 2 3-1 0-2 1.500-2 3v2c0 2-1 3-3 3"/>',
  swap: '<path d="M4 8h14M14 4l4 4-4 4M20 16H6M10 12l-4 4 4 4"/>',
  key: '<circle cx="8" cy="15" r="4"/><path d="m11 12 9-9M16 7l3 3"/>',
  qr: '<rect x="4" y="4" width="6" height="6" rx="1"/><rect x="14" y="4" width="6" height="6" rx="1"/><rect x="4" y="14" width="6" height="6" rx="1"/><path d="M14 14h2v2M20 14v6h-6M17 17h.01"/>',
  zip: '<path d="M6 3h9l4 4v14H6z"/><path d="M11 3v2M11 7v2M11 11v2M11 15v3"/>',
  dice: '<rect x="4" y="4" width="16" height="16" rx="3"/><path d="M9 9h.01M15 15h.01M15 9h.01M9 15h.01"/>',
  diff: '<path d="M8 4v10M3 9h10M15 18h6M4 20 20 4"/>',
  text: '<path d="M5 6h14M12 6v13M9 19h6"/>',
  clock: '<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/>',
  hash: '<path d="M9 4 7 20M17 4l-2 16M4 9h16M3 15h16"/>',
  cert: '<rect x="3" y="4" width="18" height="12" rx="2"/><circle cx="12" cy="16" r="3"/><path d="m10 18-1 4 3-1.500 3 1.500-1-4"/>',
  min: '<path d="M5 12h14"/>', max: '<rect x="5" y="5" width="14" height="14" rx="1.500"/>', x: '<path d="m6 6 12 12M18 6 6 18"/>',
  refresh: '<path d="M4 12a8 8 0 0 1 14-5l2 2M20 12a8 8 0 0 1-14 5l-2-2"/><path d="M20 4v5h-5M4 20v-5h5"/>',
  wrench: '<path d="M14.500 6a4.500 4.500 0 0 0-6 5.500L3 17l4 4 5.500-5.500a4.500 4.500 0 0 0 5.500-6L15 12.500 11.500 9z"/>',
  heartbeat: '<path d="M3 12h4l2-5 4 10 2-5h6"/>',
  bolt: '<path d="M13 3 5 14h6l-1 7 8-11h-6z"/>',
  calendar: '<rect x="4" y="5" width="16" height="16" rx="2"/><path d="M4 10h16M8 3v4M16 3v4"/>',
  board: '<rect x="4" y="4" width="5" height="16" rx="1"/><rect x="10.500" y="4" width="5" height="10" rx="1"/><rect x="17" y="4" width="3" height="13" rx="1"/>',
  pen: '<path d="m4 20 1-4L16 5l3 3L8 19z"/><path d="m14 7 3 3"/>',
  timer: '<circle cx="12" cy="13" r="8"/><path d="M12 9v4l2.500 1.500M9 3h6"/>',
  logout: '<path d="M10 4H5v16h5M14 8l4 4-4 4M9 12h9"/>',
  lock: '<rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/>',
});
const fieldHtml = (label, value, opts = {}) => `<div class="field"><label>${label}</label><div class="input${opts.cls ? ' ' + opts.cls : ''}">${opts.ph ? `<span class="ph">${value}</span>` : value}${opts.sel ? ic('down') : ''}</div>${opts.hint ? `<span class="hint">${opts.hint}</span>` : ''}</div>`;

function moneta() {
  return `<div class="app app-pay"><div class="body"><main class="main">
    <div class="paytop"><span class="logo">M</span><span class="brand-name">Moneta</span><span class="sp"></span><div class="seg lang"><span>Português</span><span class="on">English</span></div></div>
    <div class="pay">
      <div class="pay-form">
        <h1>Checkout</h1>
        <div class="h3">Your details</div>
        <div class="stack">
          ${fieldHtml('Email', 'ines.vale@example.com', { cls: 'dis', hint: 'Given by the app you came from; it can\'t be changed here.' })}
          ${fieldHtml('Full name', 'Ines Vale')}
          <div class="two">${fieldHtml('Billing country', 'Brazil', { sel: 1, cls: 'sel' })}${fieldHtml('CPF or CNPJ', '000.000.000-00', { ph: 1 })}</div>
          <span class="hint">Brazil pays in reais (BRL); every other country in dollars (USD).</span>
          <div class="coupon">${fieldHtml('Coupon code', '&nbsp;')}<button class="btn secondary">Apply</button></div>
          <button class="btn primary full">${ic('cardi')}Pay by card</button>
          <button class="btn text" style="align-self:center">Leave without paying</button>
        </div>
      </div>
      <aside class="pay-sum card">
        <span class="klabel">Sold by Tech Craftsmen</span>
        <div class="prod">Fortuna Plus</div>
        <div class="sub" style="margin:2px 0 12px">R$ 19,90 a month</div>
        <span class="pill">14-day free trial</span>
        <div style="margin-top:16px">
          <div class="line"><span>Quantity: 1</span><span></span></div>
          <div class="line"><span>Subtotal</span><span>R$ 19,90</span></div>
          <div class="line total"><span>Total</span><span>R$ 19,90</span></div>
        </div>
        <p class="hint" style="margin-top:14px">Your card is saved now and charged only when the trial ends.</p>
      </aside>
    </div>
  </main></div></div>`;
}

function fortuna() {
  const nav = [['dash', 'Overview', 1], ['receipt', 'Transactions'], ['repeat2', 'Recurring'], ['bank', 'Accounts'], ['cardi', 'Credit cards'], ['trend', 'Investments'], ['pie', 'Insight'], ['flag', 'Budgets'], ['star', 'Goals'], ['shapes', 'Categories'], ['label', 'Labels'], ['upload', 'Imports'], ['link', 'Connections'], ['folder', 'Data sources'], ['trash', 'Deleted records'], ['history', 'Audit trail'], ['sliders', 'Settings'], ['shield', 'Privacy']];
  const pts = [[0, 118], [40, 112], [80, 121], [120, 96], [160, 101], [200, 84], [240, 90], [280, 70]];
  const proj = [[280, 70], [320, 74], [360, 58], [400, 62], [440, 44], [480, 49], [520, 30]];
  const path = a => a.map((p, i) => (i ? 'L' : 'M') + p[0] + ' ' + p[1]).join(' ');
  return `<div class="app app-fin"><div class="body">
    <aside class="side long"><div class="brand"><span class="logo">F</span><span class="brand-name">Fortuna</span></div>
      <nav class="side-nav">${nav.map(n => `<div class="nav-item${n[2] ? ' on' : ''}">${ic(n[0])}<span>${n[1]}</span></div>`).join('')}</nav></aside>
    <main class="main">
      <div class="mtop"><span class="logo">F</span><span class="brand-name">Fortuna</span><span class="sp"></span>${ic('search', 'msearch')}</div>
      <div class="col">
        <header class="head"><div class="head-t"><h1>Projections</h1><p class="sub">Looking ahead</p></div></header>
        <div class="fin">
          <div class="card"><span class="klabel">Projected balance</span>
            <div class="fig"><small>R$</small>31,940.18</div>
            <div class="sub" style="margin-top:6px">Starting from R$ 12,480.00 <span class="up">▲ 155.9%</span></div>
            <svg class="chart" viewBox="0 0 520 150" preserveAspectRatio="none" height="210">
              <path d="M0 149.500H520M0 100H520M0 50H520" stroke="var(--border)" fill="none"/>
              <path d="${path(pts)} L280 150 L0 150 Z" fill="var(--accent)" opacity=".12"/>
              <path d="${path(pts)}" fill="none" stroke="var(--accent)" stroke-width="3" stroke-linecap="round" stroke-linejoin="round" vector-effect="non-scaling-stroke"/>
              <path d="${path(proj)}" fill="none" stroke="var(--accent)" stroke-width="3" stroke-dasharray="2 7" stroke-linecap="round" vector-effect="non-scaling-stroke"/>
            </svg>
            <div class="legend"><span><i></i>Recorded</span><span><i class="dash"></i>Projected</span></div>
          </div>
          <div style="display:flex;flex-direction:column;gap:16px;min-width:0">
            <div class="card"><span class="klabel">Net position</span><div class="fig" style="font-size:36px"><small>R$</small>84,310.27</div><div class="sub" style="margin-top:6px">As at 24 Dec 2026</div></div>
            <div class="card"><span class="klabel">Already committed</span>
              <div style="margin-top:6px">
              <div class="orow"><div><b>Rent</b><span>5 Jan</span></div><em>R$ 2,400.00</em></div>
              <div class="orow"><div><b>Card statement</b><span>10 Jan</span></div><em>R$ 3,182.44</em></div>
              <div class="orow"><div><b>Internet</b><span>12 Jan</span></div><em>R$ 119.90</em></div>
              <div class="orow"><div><b>Total</b></div><em>R$ 5,702.34</em></div></div>
            </div>
          </div>
        </div>
      </div>
    </main></div>
    ${bottom([{ icon: 'dash', text: 'Overview', on: 1 }, { icon: 'receipt', text: 'Transactions' }, { icon: 'repeat2', text: 'Recurring' }, { icon: 'bank', text: 'Accounts' }, { icon: 'menu', text: 'More' }])}
  </div>`;
}

function cerberus() {
  return `<div class="app app-auth"><div class="body"><div class="auth">
    <div class="auth-brand"><span class="logo">C</span><b>Cerberus</b></div>
    <main class="main"><div class="auth-form">
      <div class="auth-top">${ic('sliders')}<span>Settings</span></div>
      <div class="auth-m"><span class="logo">C</span><b>Cerberus</b></div>
      <h1>Sign in</h1>
      <div class="stack">
        ${fieldHtml('Email', 'artur@example.com')}
        <div class="field"><label>Password</label><div class="input focus">••••••••••••<span class="caret"></span></div></div>
        <button class="btn primary full">Sign in</button>
        <span class="hint" style="display:flex;gap:8px;align-items:center;font-size:13.5px">${ic('lock')}Signing in does not unlock your vault.</span>
      </div>
    </div></main>
  </div></div></div>`;
}

const BOOKS = [['The Left Hand of Darkness', 'Ursula K. Le Guin'], ['Solaris', 'Stanisław Lem'], ['Kindred', 'Octavia E. Butler'], ['Roadside Picnic', 'A. & B. Strugatsky'], ['A Canticle for Leibowitz', 'Walter M. Miller Jr.'], ['The Dispossessed', 'Ursula K. Le Guin'], ['Dawn', 'Octavia E. Butler'],
  ['The Invention of Morel', 'Adolfo Bioy Casares'], ['We', 'Yevgeny Zamyatin'], ['The Stars My Destination', 'Alfred Bester'], ['His Master\'s Voice', 'Stanisław Lem'], ['Non-Stop', 'Brian Aldiss'], ['The Cyberiad', 'Stanisław Lem'], ['Parable of the Sower', 'Octavia E. Butler']];
function alexandria() {
  const nav = [{ icon: 'home', text: 'Home' }, { icon: 'bookmark', text: 'Bookmarks' }, { icon: 'book', text: 'Books', on: 1 }, { icon: 'comic', text: 'Comic books' }, { icon: 'film', text: 'Videos' }, { icon: 'note', text: 'Notes' }, { icon: 'globe', text: 'Pages' }, { icon: 'image', text: 'Images' }];
  return `<div class="app app-lib">
    <div class="menubar"><span>Library</span><span>Settings</span></div>
    <div class="body">
      ${side('A', 'Alexandria', nav, '')}
      <main class="main"><div class="col">
        <div class="crumbs"><span>Books</span>${ic('right')}<b>Science fiction</b></div>
        <header class="head" style="margin-top:14px"><div class="head-t"><h1>Science fiction</h1></div>${ic('star')}</header>
        <div class="tools" style="margin-top:24px">
          <div class="search">${ic('search')}<span>Search the library</span></div>
          <span class="chip">All types${ic('down')}</span><span class="chip">Order by · Name${ic('down')}</span>
          <span class="sp"></span>
          <div class="seg"><span>${ic('rows')}</span><span>${ic('listmusic')}</span><span class="on">${ic('grid')}</span></div>
        </div>
        <div class="books">${BOOKS.map((b, i) => `<div class="book"><div class="cv" style="background:${cover(i + 3)}"><span>${b[0]}</span></div><b>${b[0]}</b><span>${b[1]}</span></div>`).join('')}</div>
      </div></main>
    </div>
    <div class="strip">${ic('refresh')}<span>Scanning… 1,204 of 3,580</span><div class="bar"><i style="width:34%"></i></div><span class="sp"></span><button class="btn secondary">Pause</button><button class="btn text">Cancel</button></div>
  </div>`;
}

function chimera() {
  const tools = [['braces', 'Format JSON'], ['braces', 'Format SQL'], ['braces', 'Format XML'], ['swap', 'Convert JSON to YAML'], ['swap', 'Convert a JSON array to CSV'], ['swap', 'Convert a JSON array to a table'], ['link', 'Encode URL'], ['link', 'Decode URL'],
    ['hash', 'Encode HTML'], ['hash', 'Decode HTML'], ['key', 'Create JWT'], ['key', 'Inspect JWT'], ['qr', 'Encode QR code'], ['qr', 'Decode QR code'], ['zip', 'Compress to GZIP'], ['zip', 'Decompress GZIP'],
    ['dice', 'Generate UUID or GUID'], ['dice', 'Generate Password'], ['dice', 'Generate Lorem Ipsum'], ['diff', 'Compare text'], ['diff', 'Compare lists'], ['text', 'Analyze text'], ['text', 'Transform text'], ['clock', 'Convert a date'],
    ['clock', 'Parse a cron expression'], ['hash', 'Convert a number base'], ['cert', 'Inspect a certificate'], ['cert', 'Convert a certificate'], ['text', 'Escape text'], ['text', 'Unescape text'], ['dice', 'Generate Synthetic People'], ['dice', 'Generate Synthetic Cards']];
  return `<div class="app app-tools"><div class="body"><main class="main">
    <div class="tools-top"><span class="logo">X</span><span class="brand-name">Chimera</span><span class="sp"></span>
      <div class="seg lang"><span class="on">English</span><span>Português</span></div>
      <div class="seg"><span>${ic('sun')}Light</span><span class="on">${ic('moon')}Dark</span></div></div>
    <div class="col">
      <header class="head"><div class="head-t"><h1>Chimera</h1><p class="sub">Developer toolbox</p></div></header>
      <div class="tgrid">${tools.map((t, i) => `<div class="tool${i === 5 ? ' hov' : ''}">${ic(t[0])}<span>${t[1]}</span></div>`).join('')}</div>
    </div>
  </main></div></div>`;
}

function maestro() {
  const projects = [['yggdrasil', 'running', 1], ['heimdall-api', ''], ['fortuna-ui', ''], ['moneta-api', ''], ['mosaic-ui', '']];
  return `<div class="app app-work">
    <div class="wchrome"><span class="logo">M</span><span>Maestro</span><div class="wc"><span>${ic('min')}</span><span>${ic('max')}</span><span>${ic('x')}</span></div></div>
    <div class="body">
      <aside class="side"><div style="display:flex;align-items:center;padding:0 10px 10px"><span class="klabel">Projects</span><span class="sp"></span>${ic('plus')}</div>
        <nav class="side-nav">${projects.map(p => `<div class="nav-item${p[2] ? ' on' : ''}">${ic('folder')}<span>${p[0]}</span>${p[1] ? `<small>${p[1]}</small>` : ''}</div>`).join('')}</nav>
        <div class="side-foot" style="background:none;padding:8px 10px;color:var(--muted);font-weight:600">${ic('trash')}<span>Deleted projects</span></div></aside>
      <div class="wpanel" style="flex:1">
        <div class="whead"><div><h1>yggdrasil</h1><span class="path">~/repositories/yggdrasil</span></div><span class="sp"></span>
          <button class="btn secondary">${ic('refresh')}Refresh</button><button class="btn secondary">${ic('wrench')}Project tools</button><button class="btn primary">${ic('play')}Start run</button></div>
        <div class="wtabs"><div class="seg"><span class="on">Tasks</span><span>Automations</span><span>Health</span></div></div>
        <div class="steps">
          <div class="step done"><span class="dot">${ic('check')}</span><b>Plan</b><span class="mono m">claude · opus · 1m 12s</span></div>
          <div class="step run"><span class="dot"></span><b>Implement</b><span class="mono m">claude · sonnet · running 4m 03s</span></div>
          <div class="step"><span class="dot"></span><b>Review</b><span class="mono m">codex · queued</span></div>
          <div class="step"><span class="dot"></span><b>Verify</b><span class="mono m">claude · haiku · queued</span></div>
        </div>
        <div class="term"><b>maestro/run-0412</b> on yggdrasil<br><span class="a">›</span> Reading scripts/run-check.sh<br><span class="a">›</span> Editing scripts/test_run_check.py (+38 −4)<br><span class="a">›</span> Running python3 -m unittest test_run_check<br>Ran 14 tests in 2.31s — OK<br><b>$</b> <span class="a">▍</span></div>
      </div>
      <div class="wpanel insp"><span class="klabel" style="margin-bottom:8px">Project details</span>
        <div class="kv"><span>Source</span><b>Local folder</b></div><div class="kv"><span>Project</span><b>yggdrasil</b></div><div class="kv"><span>Folder</span><b>yggdrasil</b></div>
        <div class="kv"><span>Path</span><b class="mono" style="color:var(--text)">/home/dev/repositories/yggdrasil</b></div><div class="kv"><span>Pane</span><b>Tasks</b></div></div>
    </div>
    <div class="wstatus"><span>yggdrasil · Tasks</span><span class="sp"></span><span>Ctrl+\` terminal</span><span>maestro 1.4.2</span></div>
  </div>`;
}

function mosaic() {
  const nav = [{ icon: 'note', text: 'Notes' }, { icon: 'board', text: 'Projects' }, { icon: 'trash', text: 'Trash' }, { icon: 'sliders', text: 'Settings' }, { icon: 'user', text: 'Account' }];
  const task = (t, k, due, icon) => `<div class="task">${icon ? ic(icon) : '<i class="box"></i>'}<b>${t}</b>${due ? `<span class="due">${due}</span>` : ''}<span class="key">${k}</span></div>`;
  return `<div class="app app-today"><div class="body">
    ${side('M', 'Mosaic', nav, `<div class="side-foot" style="background:none;color:var(--muted);font-weight:600">${ic('logout')}<span>Sign out</span><span class="sp"></span><div class="seg" style="--ctl:36px"><span class="on">${ic('monitor')}</span><span>${ic('sun')}</span><span>${ic('moon')}</span></div></div>`)}
    <main class="main">
      <div class="mtop"><span class="logo">M</span><span class="brand-name">Mosaic</span><span class="sp"></span>${ic('search', 'msearch')}</div>
      <div class="col">
        <header class="head"><div class="head-t"><h1>Today</h1><p class="sub">Thursday, 24 December</p></div></header>
        <div class="today">
          <div class="card"><span class="klabel">Focus session</span><div class="focus"><span class="t">25:00</span><div style="flex:1;min-width:0"><b style="font-weight:600">Write the release notes</b><div class="sub">MOS-118</div></div><button class="btn primary">${ic('play')}Start</button></div></div>
          <div class="card"><span class="klabel">Go to</span><div class="goto"><span class="chip">${ic('calendar')}Calendar</span><span class="chip">${ic('board')}Boards</span><span class="chip">${ic('pen')}Drawings</span><span class="chip">${ic('timer')}Pomodoro</span></div></div>
          <div class="card"><span class="klabel">Due today and overdue</span>${task('Reply to the accountant', 'HOME-7', 'Overdue')}${task('Renew the domain', 'OPS-31')}${task('Review the calendar export', 'MOS-121')}</div>
          <div class="card"><span class="klabel">Planned for today</span>${task('Write the release notes', 'MOS-118')}${task('Sketch the roadmap zoom', 'MOS-109')}${task('Pair a second device', 'MOS-97')}</div>
          <div class="card"><span class="klabel">Milestones due</span>${task('1.3 — Calendar subscriptions', 'MOS', '', 'flag')}</div>
          <div class="card"><span class="klabel">Notes</span>${task('Meeting notes — 22 Dec', 'Work', '', 'note')}${task('Books to read', 'Personal', '', 'note')}</div>
        </div>
      </div>
    </main></div>
    ${bottom([{ icon: 'dash', text: 'Today', on: 1 }, { icon: 'note', text: 'Notes' }, { icon: 'board', text: 'Projects' }, { icon: 'menu', text: 'More' }])}
  </div>`;
}

Object.assign(window.SCREENS, { moneta, fortuna, cerberus, alexandria, chimera, maestro, mosaic });
