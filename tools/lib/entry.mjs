import { realpathSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { parseArgs } from 'node:util';

// True when the module of `importMetaUrl` is the script Node was started with.
// Node resolves symbolic links for import.meta.url but not for argv[1], so both
// sides are resolved: a checkout reached through a link still runs its CLIs.
export function isEntryPoint(importMetaUrl) {
  if (!process.argv[1]) return false;
  try {
    return realpathSync(process.argv[1]) === realpathSync(fileURLToPath(importMetaUrl));
  } catch {
    return false;
  }
}

// Runs `main` with the CLI's string options (`names`) parsed from argv; an
// unknown argument or a thrown error prints `name: message` and exits 1.
export function runCli(name, names, main) {
  try {
    const { values } = parseArgs({
      args: process.argv.slice(2),
      options: Object.fromEntries(names.map((n) => [n, { type: 'string' }])),
      strict: true,
      allowPositionals: false,
    });
    main(values);
  } catch (e) {
    console.error(`${name}: ${e.message}`);
    process.exit(1);
  }
}
