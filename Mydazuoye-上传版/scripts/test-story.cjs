// Execute the real ArkTS model and the same Hypium test file on the host.
// Only Hypium assertions are replaced; no story rules are reimplemented.
const fs = require('fs');
const path = require('path');
const Module = require('module');
const assert = require('assert/strict');
const ts = require('C:/Program Files/Huawei/DevEco Studio/sdk/default/openharmony/ets/build-tools/ets-loader/node_modules/typescript');
const root = path.resolve(__dirname, '..');
const lines = [`StoryEngine host verification | ${new Date().toISOString()}`, 'Real ArkTS sources transpiled with DevEco SDK TypeScript. Hypium assertions adapted to node:assert.', ''];
let passed = 0; let failed = 0;
const mock = {
  describe: (name, run) => run(),
  it: (name, flags, run) => {
    try { run(); passed++; lines.push(`PASS | ${name}`); }
    catch (e) { failed++; lines.push(`FAIL | ${name} | ${e.stack}`); }
  },
  expect: (value) => ({
    assertTrue: () => assert.equal(value, true), assertFalse: () => assert.equal(value, false),
    assertEqual: (expected) => assert.deepEqual(value, expected),
    assertContain: (expected) => assert.ok(value.includes(expected))
  })
};
const originalLoad = Module._load;
Module._load = function(name, parent, isMain) { return name === '@ohos/hypium' ? mock : originalLoad.call(this,name,parent,isMain); };
require.extensions['.ets'] = (module, filename) => {
  const output = ts.transpileModule(fs.readFileSync(filename,'utf8'), {
    compilerOptions: { module: ts.ModuleKind.CommonJS, target: ts.ScriptTarget.ES2021 }
  });
  module._compile(output.outputText, filename);
};
require(path.join(root,'entry/src/test/StoryEngine.test.ets')).default();
lines.push('',`Result: ${passed} passed, ${failed} failed.`,
  'Scope: story logic, choices, puzzles, limits, graph integrity, JSON validation, independent snapshots and manual slots.',
  'Device Preferences durability and ArkUI layout require native preview/device verification separately.');
const result = lines.join('\n')+'\n';
fs.mkdirSync(path.join(root,'docs'),{recursive:true});
fs.writeFileSync(path.join(root,'docs/story-test-results.txt'),result);
console.log(result); process.exitCode = failed ? 1 : 0;
