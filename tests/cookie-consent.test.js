const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const SCRIPT_PATH = path.join(__dirname, '..', 'public', 'js', 'cookie-consent.js');
const SCRIPT_SOURCE = fs.readFileSync(SCRIPT_PATH, 'utf8');
const METRICOOL_HASH = 'e46f6f1f548ef1c24cc120ed3c20a69b';

function createConsentHarness(initialChoice) {
  const elements = {};
  const scripts = [];
  const trackerCalls = [];
  const handlers = {};
  const bannerClasses = new Set();
  let choice = initialChoice;
  let onReady;

  const banner = {
    classList: {
      add: (value) => bannerClasses.add(value),
      remove: (value) => bannerClasses.delete(value),
    },
  };
  const acceptButton = { addEventListener: (event, handler) => { handlers.accept = handler; } };
  const rejectButton = { addEventListener: (event, handler) => { handlers.reject = handler; } };
  elements['cookie-consent-banner'] = banner;
  elements['btn-accept-cookies'] = acceptButton;
  elements['btn-reject-cookies'] = rejectButton;

  const document = {
    addEventListener: (event, handler) => {
      if (event === 'DOMContentLoaded') onReady = handler;
    },
    getElementById: (id) => elements[id] || null,
    createElement: (tagName) => ({ tagName }),
    head: {
      appendChild: (script) => {
        scripts.push(script);
        elements[script.id] = script;
      },
    },
  };
  const window = {
    beTracker: {
      t: (data) => trackerCalls.push(data),
    },
  };
  const localStorage = {
    getItem: () => choice,
    setItem: (key, value) => {
      if (key === 'consentChoice') choice = value;
    },
  };

  vm.runInNewContext(SCRIPT_SOURCE, {
    document,
    localStorage,
    window,
    setTimeout: (callback) => callback(),
  });

  return {
    accept: () => handlers.accept(),
    bannerClasses,
    choice: () => choice,
    onReady: () => onReady(),
    reject: () => handlers.reject(),
    scripts,
    trackerCalls,
  };
}

test('Metricool consent integration', async (t) => {
  await t.test('loads the tracker only after opt-in and initializes its account', () => {
    const harness = createConsentHarness(null);

    harness.onReady();
    assert.strictEqual(harness.scripts.some((script) => script.id === 'metricool-tracker-script'), false);

    harness.accept();
    assert.strictEqual(harness.choice(), 'granted');
    assert.strictEqual(harness.bannerClasses.has('show'), false);

    const metricoolScript = harness.scripts.find((script) => script.id === 'metricool-tracker-script');
    assert.ok(metricoolScript);
    assert.strictEqual(metricoolScript.src, 'https://tracker.metricool.com/resources/be.js');
    assert.strictEqual(metricoolScript.async, true);
    assert.deepStrictEqual(harness.trackerCalls, []);

    metricoolScript.onload();
    assert.strictEqual(JSON.stringify(harness.trackerCalls[0]), JSON.stringify({ hash: METRICOOL_HASH }));
  });

  await t.test('does not load tracking when consent is declined', () => {
    const harness = createConsentHarness('denied');

    harness.onReady();
    assert.strictEqual(harness.scripts.length, 0);

    harness.reject();
    assert.strictEqual(harness.choice(), 'denied');
    assert.strictEqual(harness.scripts.length, 0);
  });

  await t.test('restores tracking for previously granted consent without duplicates', () => {
    const harness = createConsentHarness('granted');

    harness.onReady();
    harness.accept();

    assert.strictEqual(harness.scripts.filter((script) => script.id === 'metricool-tracker-script').length, 1);
  });
});
