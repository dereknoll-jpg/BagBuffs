const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');
const { lua, lauxlib, lualib, to_luastring, to_jsstring } = require('fengari');
const parse = require('luaparse').parse;
const root = path.resolve(__dirname, '..');
const addon = path.join(root, 'BagBuffs');
const toc = fs.readFileSync(path.join(addon, 'BagBuffs.toc'), 'utf8');
assert.match(toc, /## Interface: 16001/);
assert.doesNotMatch(toc, /^## (?:Dependencies|RequiredDeps|OptionalDeps):/m);
assert.ok(!fs.existsSync(path.join(root,'SatchelSense')) && !fs.existsSync(path.join(root,'PocketBuffs')));
const version = toc.match(/^## Version: (.+)$/m)[1].trim();
assert.ok(fs.readFileSync(path.join(addon, 'Core.lua'), 'utf8').includes('P.name, P.version = "BagBuffs", "' + version + '"'));
assert.ok(fs.readFileSync(path.join(addon, 'RELEASE-NOTES.md'), 'utf8').startsWith('## ' + version + ' - '));
const pkgmeta = fs.readFileSync(path.join(root, '.pkgmeta'), 'utf8');
assert.match(pkgmeta, /filename: BagBuffs\/RELEASE-NOTES\.md/);
assert.ok(pkgmeta.includes('BagBuffs/BagBuffs: BagBuffs'));
assert.doesNotMatch(pkgmeta,/BagBuffs\/(?:PocketBuffs|SatchelSense):/);
const files = toc.split(/\r?\n/).filter(x => x && !x.startsWith('#'));
for (const file of files) assert.ok(fs.existsSync(path.join(addon, file)), `Missing ${file}`);
for (const [name, size] of [['AddonIcon', 64], ['PouchArt', 256]]) {
  const bytes = fs.readFileSync(path.join(addon, 'Media', name + '.tga'));
  assert.equal(bytes[2], 2);
  assert.equal(bytes[16], 32);
  assert.equal(bytes[17], 0x28);
  assert.equal(bytes.readUInt16LE(12), size);
  assert.equal(bytes.readUInt16LE(14), size);
  assert.equal(bytes.length, 18 + size * size * 4);
}
const avatar = fs.readFileSync(path.join(root, 'Branding', 'BagBuffs-400.png'));
const tab = fs.readFileSync(path.join(addon, 'Media', 'BagLeatherTab.tga'));
assert.equal(tab.readUInt16LE(12),32);
assert.equal(tab.readUInt16LE(14),32);
for (let columns=1;columns<=8;columns++) for (let rows=1;rows<=8;rows++) {
  const bytes=fs.readFileSync(path.join(addon,'Media','BagSkin'+columns+'x'+rows+'.tga'));
  const width=bytes.readUInt16LE(12), height=bytes.readUInt16LE(14);
  assert.equal(bytes[2],2); assert.equal(bytes[16],32); assert.equal(bytes[17],0x28);
  assert.ok(width>=64 && (width & (width-1))===0 && height>=64 && (height & (height-1))===0);
  assert.equal(bytes.length,18+width*height*4);
  assert.ok(bytes[18+4*(width*(height/2)+width/2)+3]>=240,'Leather lining must fill the middle');
  assert.equal(bytes[21],0,'Rounded outside corner must stay transparent');
}
assert.equal(avatar.readUInt32BE(16), 400);
assert.equal(avatar.readUInt32BE(20), 400);
const L = lauxlib.luaL_newstate();
lualib.luaL_openlibs(L);
function run(source, name) {
  if (lauxlib.luaL_loadbuffer(L, to_luastring(source), null, to_luastring(name)) !== lua.LUA_OK ||
      lua.lua_pcall(L, 0, 0, 0) !== lua.LUA_OK) throw Error(`${name}: ${to_jsstring(lua.lua_tostring(L, -1))}`);
}
run(fs.readFileSync(path.join(__dirname, 'wow-mock.lua'), 'utf8'), 'WoW mock');
for (const file of files.filter(x => x.endsWith('.lua'))) {
  const source = fs.readFileSync(path.join(addon, file), 'utf8');
  parse(source, { luaVersion: '5.1' });
  run(`assert(load(${JSON.stringify(source)}, ${JSON.stringify(file)}))('BagBuffs', TEST_NS)`, file);
}
run(fs.readFileSync(path.join(__dirname, 'behavior.lua'), 'utf8'), 'Behavior');
run(fs.readFileSync(path.join(__dirname, 'editing-cooldowns.lua'), 'utf8'), 'Editing, item bindings and cooldowns');
run(fs.readFileSync(path.join(__dirname, 'grid-editing.lua'), 'utf8'), 'Direct grid editing');
run(fs.readFileSync(path.join(__dirname, 'drag-release-slots.lua'), 'utf8'), 'Drag release recovery and persistent grid slots');
run(fs.readFileSync(path.join(__dirname, 'auto-organizing.lua'), 'utf8'), 'Automatic organizing and new-item highlights');
run(fs.readFileSync(path.join(__dirname, 'single-addon.lua'), 'utf8'), 'Standalone addon and saved profile');
run(fs.readFileSync(path.join(__dirname, 'ui-polish.lua'), 'utf8'), 'UI preview and item menus');
console.log('PASS: Lua 5.1 syntax, packaging, discovery, layout, combat stability, settings, recovery and bindings.');
