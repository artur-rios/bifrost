// Per-app accent options. Each option has two values:
//   light: the accent in the light theme (fills with white text, and reads as text on white)
//   dark:  the accent in the dark theme (fills with near-black text, and reads as text on black).
//          The dark value is also the logo colour.
const APPS = {
  heimdall: { name: 'Heimdall', what: 'Identity and sign-in for your apps: scopes, persons, applications, permissions.', who: 'System admins, scope admins and signed-in users.', ships: 'Web, Android, Linux, Windows',
    accents: [
      { id: 'bifrost', name: 'Bifröst blue', light: '#1459b3', dark: '#62b0ff', why: 'The colour people already trust for signing in, and the sky end of the rainbow bridge. Close to today\'s blue, so nothing feels moved.' },
      { id: 'aurora', name: 'Aurora teal', light: '#0a6b70', dark: '#3fd0c9', why: 'Northern lights over the bridge. Calmer than blue and less "corporate login", but it sits near Mosaic\'s teal.' },
      { id: 'gjallar', name: 'Gjallarhorn gold', light: '#855800', dark: '#f5b83d', why: 'The gold of Heimdall\'s horn. Distinctive for an identity service, but warm gold reads as "warning" next to real warnings.' },
    ] },
  moneta: { name: 'Moneta', what: 'The checkout customers pay on, their customer area, and the seller area.', who: 'Customers paying, sellers running their accounts.', ships: 'Web',
    accents: [
      { id: 'mint', name: 'Mint green', light: '#0d6e45', dark: '#3ddc84', why: 'Moneta is where the word "mint" comes from, and green is the colour of a payment going through. A green Pay button needs no explanation.' },
      { id: 'indigo', name: 'Indigo', light: '#4640c9', dark: '#9a97ff', why: 'The colour payment products use to look dependable. Keeps green free to mean only "paid".' },
      { id: 'copper', name: 'Copper', light: '#a14910', dark: '#ff9a57', why: 'The metal of a coin. Warm and unusual for payments, but orange near an amount can look like a caution.' },
    ] },
  fortuna: { name: 'Fortuna', what: 'Personal finance: accounts, cards, investments, and projections of what comes next.', who: 'One person looking after their own money.', ships: 'Web, Android, Linux, Windows',
    accents: [
      { id: 'gold', name: 'Fortune gold', light: '#855800', dark: '#f4bf3a', why: 'Gold is fortune. And in a finance app green and red already mean income and expense, so the accent should be neither.' },
      { id: 'emerald', name: 'Emerald', light: '#11703f', dark: '#44d17f', why: 'Growth, and close to today\'s green. But it collides with "income is green" and with Moneta.' },
      { id: 'sky', name: 'Sky', light: '#0a6680', dark: '#4cc9f0', why: 'Cool and analytical, good behind charts. Neutral about money, and a little anonymous.' },
    ] },
  cerberus: { name: 'Cerberus', what: 'An end-to-end encrypted vault for passwords, credentials and notes.', who: 'Anyone keeping secrets safe, on every device.', ships: 'Web, Android, Linux, Windows',
    accents: [
      { id: 'violet', name: 'Underworld violet', light: '#7438c2', dark: '#c08cff', why: 'Night, secrecy, the underworld the hound guards. Keeps today\'s purple and stays far from the error red.' },
      { id: 'ember', name: 'Ember', light: '#a8480a', dark: '#ff8a3d', why: 'The glow in the hound\'s eyes. Striking on black, but a warm accent in a vault can read as an alarm.' },
      { id: 'steel', name: 'Vault steel', light: '#3a5f8a', dark: '#8fb8e8', why: 'A steel door. Sober and safe, close to Heimdall\'s blue and the least memorable of the three.' },
    ] },
  orpheus: { name: 'Orpheus', what: 'A music player for the files already on your machine.', who: 'One listener with their own library.', ships: 'Android, Linux, Windows',
    accents: [
      { id: 'rose', name: 'Stage rose', light: '#b31e62', dark: '#ff6fa8', why: 'A voice that moved the underworld: warm, emotional, alive on a black stage. No other app in the family is near it.' },
      { id: 'electric', name: 'Electric violet', light: '#7335d8', dark: '#b58cff', why: 'Night-club neon. Very "music", but it would sit next to Cerberus\'s violet.' },
      { id: 'coral', name: 'Coral', light: '#b03d1e', dark: '#ff8562', why: 'The warm wood of a lyre. Friendly, though close to the error red in the light theme.' },
    ] },
  alexandria: { name: 'Alexandria', what: 'Your personal library: browse, watch, read and organise what is on your disk.', who: 'One person and their collection.', ships: 'Linux, Windows',
    accents: [
      { id: 'terracotta', name: 'Terracotta', light: '#a3431c', dark: '#f08a5d', why: 'Clay tablets, leather bindings, warm reading light. It is the warm band of today\'s icon promoted to the whole accent.' },
      { id: 'papyrus', name: 'Papyrus', light: '#7a5a0a', dark: '#e3b755', why: 'The colour of the scrolls. Quiet and bookish, but close to Fortuna\'s gold.' },
      { id: 'mediterranean', name: 'Mediterranean', light: '#1f5c99', dark: '#74aee8', why: 'Today\'s blue, the sea at Alexandria\'s harbour. Familiar, but shared with Heimdall and cold for a reading room.' },
    ] },
  chimera: { name: 'Chimera', what: 'A developer toolbox: convert, encode, format, compare and generate test data.', who: 'Developers, at a desk.', ships: 'Web, Linux, Windows',
    accents: [
      { id: 'lime', name: 'Acid lime', light: '#4a6a00', dark: '#b5e34a', why: 'Terminal green pushed toward yellow: unmistakably a developer tool, electric on black, and nobody else in the family is near it.' },
      { id: 'flame', name: 'Flame', light: '#b24600', dark: '#ff8a3d', why: 'The Chimera breathes fire. Energetic, but shared territory with Alexandria\'s terracotta.' },
      { id: 'amethyst', name: 'Amethyst', light: '#6750a4', dark: '#c3a6ff', why: 'Today\'s purple (the Material default it was born with). Fine, but it was never chosen.' },
    ] },
  maestro: { name: 'Maestro', what: 'Design and run AI-agent workflows against local projects.', who: 'Developers orchestrating agents.', ships: 'Linux, Windows',
    accents: [
      { id: 'indigo', name: 'Concert indigo', light: '#4a48c8', dark: '#9f9dff', why: 'The dark of a concert hall before the first note. Today\'s indigo, tuned to the shared neutrals.' },
      { id: 'cyan', name: 'Signal cyan', light: '#086a82', dark: '#45d0ee', why: 'Electric, machine-like: agents at work. Clear on black, near Mosaic\'s teal.' },
      { id: 'curtain', name: 'Curtain crimson', light: '#ad2145', dark: '#ff7088', why: 'The red curtain. Dramatic, but a red accent fights the red that means "this run failed".' },
    ] },
  mosaic: { name: 'Mosaic', what: 'Notes, drawings, tasks, calendar and Pomodoro, end-to-end encrypted.', who: 'People organising their work and life.', ships: 'Web (PWA), Android, Linux, Windows',
    accents: [
      { id: 'teal', name: 'Glass teal', light: '#0a6a68', dark: '#40d4d0', why: 'Today\'s accent and one of the four tiles of today\'s mark. Calm enough to write in all day.' },
      { id: 'vermilion', name: 'Vermilion', light: '#b53a1a', dark: '#ff8660', why: 'The red-orange tile of today\'s mark. Lively, but close to the error red and to Alexandria.' },
      { id: 'saffron', name: 'Saffron', light: '#855800', dark: '#f6bd3b', why: 'The gold tile of today\'s mark. Cheerful, but shared with Fortuna and weak as link text on white.' },
    ] },
};
if (typeof window !== 'undefined') window.APPS = APPS;
if (typeof module !== 'undefined') module.exports = { APPS };
