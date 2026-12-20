import { createServer } from 'node:http';
import { readFile } from 'node:fs/promises';
import { existsSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { oracleHandler } from './oracle-api.mjs';
import { portraitHandler } from './portrait-api.mjs';

const envPath = fileURLToPath(new URL('./.env', import.meta.url));
if (typeof process.loadEnvFile === 'function' && existsSync(envPath)) process.loadEnvFile(envPath);

const assets = new Map([
  ['/', ['index.html', 'text/html; charset=utf-8']],
  ['/index.html', ['index.html', 'text/html; charset=utf-8']],
  ['/style.css', ['style.css', 'text/css; charset=utf-8']],
  ['/app.mjs', ['app.mjs', 'text/javascript; charset=utf-8']],
  ['/story.mjs', ['story.mjs', 'text/javascript; charset=utf-8']],
]);
assets.set('/hub.html', ['hub.html', 'text/html; charset=utf-8']);
assets.set('/hub.css', ['hub.css', 'text/css; charset=utf-8']);
assets.set('/hub.mjs', ['hub.mjs', 'text/javascript; charset=utf-8']);
assets.set('/deck.mjs', ['deck.mjs', 'text/javascript; charset=utf-8']);
assets.set('/music.mjs', ['music.mjs', 'text/javascript; charset=utf-8']);
assets.set('/relics.mjs', ['relics.mjs', 'text/javascript; charset=utf-8']);
assets.set('/people.mjs', ['people.mjs', 'text/javascript; charset=utf-8']);
assets.set('/dailies.mjs', ['dailies.mjs', 'text/javascript; charset=utf-8']);
assets.set('/minigames.mjs', ['minigames.mjs', 'text/javascript; charset=utf-8']);
assets.set('/life-portraits.mjs', ['life-portraits.mjs', 'text/javascript; charset=utf-8']);
for (const age of ['00','07','13','20','28','38','48','58']) {
  const path = `assets/life/age-${age}.webp`;
  assets.set('/' + path, [path, 'image/webp']);
}
assets.set('/assets/room-theme.ogg', ['assets/room-theme.ogg', 'audio/ogg']);
for (const file of ['modules/event','modules/achievement','functions/condition']) {
  const path = 'vendor/lifeRestart/src/' + file + '.js';
  assets.set('/' + path, [path, 'text/javascript; charset=utf-8']);
}
assets.set('/vendor/lifeRestart/LICENSE', ['vendor/lifeRestart/LICENSE','text/plain; charset=utf-8']);
for (const name of ['tarot-room', 'room-character', 'neighborhood-map', ...Array.from({ length: 6 }, (_, i) => 'gear-' + i)]) {
  const path = 'assets/' + name + '.webp';
  assets.set('/' + path, [path, 'image/webp']);
}
for (const name of ['chest-armor','boots','ring','amulet','spell-book','spell-scroll','magic-staff','helmet']) {
  const path = 'assets/relics/' + name + '.png';
  assets.set('/' + path, [path, 'image/png']);
}
for (let number = 1; number <= 100; number++) {
  const path = 'assets/portraits/' + String(number).padStart(2,'0') + '.png';
  assets.set('/' + path, [path, 'image/png']);
}
for (let family = 0; family < 8; family++) {
  for (let variant = 0; variant < 12; variant++) {
    const path = `assets/relics/optional/rltile-${family}-${variant}.png`;
    assets.set('/' + path, [path, 'image/png']);
  }
}
const host = '127.0.0.1';
const apiMode = process.argv.includes('--godot-api');
const port = apiMode ? 4190 : Number(process.env.PORT ?? 4173);
const webRoot = new URL('./web/', import.meta.url);
const note = oracleHandler({ key: process.env.OPENAI_API_KEY, model: process.env.OPENAI_MODEL });
const portrait = portraitHandler({ key: process.env.OPENAI_API_KEY, model: process.env.OPENAI_IMAGE_MODEL });

createServer(async (request, response) => {
  const [path] = request.url.split('?');
  if (path === '/api/oracle-note') return note(request, response);
  if (path === '/api/portrait') return portrait(request, response);
  const asset = assets.get(path);
  if (!asset) {
    response.writeHead(404).end();
    return;
  }
  const [name, contentType] = asset;
  try {
    const body = await readFile(new URL(name, webRoot));
    response.writeHead(200, { 'Content-Type': contentType, 'Cache-Control': 'no-store' }).end(body);
  } catch {
    response.writeHead(500).end();
  }
}).listen(port, host, () => {
  console.log(`타로 인생기: http://${host}:${port}`);
});
