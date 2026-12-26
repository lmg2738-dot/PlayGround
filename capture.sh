#!/usr/bin/env bash
set -Eeuo pipefail
PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"
: "${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL}"
: "${CAPTURE_DIR:?Set CAPTURE_DIR to the evidence output directory}"

run() { /usr/bin/time -p "$@"; }
run mkdir -p "$CAPTURE_DIR"
run node <<'NODE'
const fs = require('node:fs');
const path = require('node:path');
const { createRequire } = require('node:module');
const home = process.env.HOME;
const runtime = path.join(home, '.local/share/omgithub-playwright');
const runtimeRequire = createRequire(path.join(runtime, 'package.json'));
const { chromium } = runtimeRequire('playwright');
const configPath = path.join(runtime, process.platform === 'darwin' ? 'metal.json' : 'linux.json');
const output = path.resolve(process.env.CAPTURE_DIR);
const target = process.env.CAPTURE_URL;
const infra = error => Object.assign(error instanceof Error ? error : new Error(String(error)), { exitCode: 75 });
let browser;
let exitCode = 0;
(async () => {
  let config;
  try { config = JSON.parse(fs.readFileSync(configPath, 'utf8')); }
  catch (error) { throw infra(`Browser configuration unavailable: ${error.message}`); }
  if (process.platform === 'linux') {
    try { process.env.DISPLAY ||= ':' + fs.readFileSync(path.join(runtime, 'display'), 'utf8').trim(); }
    catch (error) { throw infra(`Browser display unavailable: ${error.message}`); }
  }
  try { browser = await chromium.launch({ ...config.browser.launchOptions, timeout: 30000 }); }
  catch (error) { throw infra(`Browser launch failed: ${error.message}`); }

  for (const [name, width, height] of [['desktop', 1280, 900], ['mobile', 390, 844]]) {
    let page;
    try { page = await browser.newPage({ viewport: { width, height }, deviceScaleFactor: 1 }); }
    catch (error) { throw infra(`Could not create ${name} page: ${error.message}`); }
    page.setDefaultTimeout(30000);
    const renderErrors = [];
    page.on('pageerror', error => renderErrors.push(`Page error: ${error.message}`));
    page.on('console', message => { if (message.type() === 'error') renderErrors.push(`Console error: ${message.text()}`); });
    page.on('response', response => {
      if (response.status() >= 400 && new URL(response.url()).origin === new URL(target).origin) {
        renderErrors.push(`HTTP ${response.status()}: ${response.url()}`);
      }
    });

    let response;
    try { response = await page.goto(target, { waitUntil: 'load', timeout: 45000 }); }
    catch (error) {
      await page.close().catch(() => {});
      throw infra(`Navigation failed for ${target}: ${error.message}`);
    }
    if (!response || !response.ok()) {
      const status = response?.status();
      await page.close().catch(() => {});
      const temporary = !status || [408, 425, 429, 500, 502, 503, 504].includes(status);
      const error = new Error(`Preview returned HTTP ${status || 'no response'} for ${target}`);
      error.exitCode = temporary ? 75 : 1;
      throw error;
    }

    try {
      await page.locator('body').waitFor({ state: 'visible' });
      await page.waitForFunction(() => document.readyState === 'complete' && document.body && document.body.innerText.trim().length > 0);
      await page.locator('#board').waitFor({ state: 'visible', timeout: 15000 });
      await page.locator('#start').click();
      await page.locator('#overlay.hidden').waitFor({ state: 'attached', timeout: 10000 });
      await page.waitForFunction(() => {
        const canvas = document.querySelector('#board');
        if (!canvas || !canvas.width || !canvas.height) return false;
        const ctx = canvas.getContext('2d');
        const pixels = ctx.getImageData(0, 0, canvas.width, canvas.height).data;
        for (let i = 0; i < pixels.length; i += 160) if (pixels[i] || pixels[i + 1] || pixels[i + 2]) return true;
        return false;
      }, { timeout: 10000 });
      await page.screenshot({ path: path.join(output, `final-${name}.png`), fullPage: true, timeout: 30000 });
    } catch (error) {
      if (error.name === 'TimeoutError' && !renderErrors.length) renderErrors.push(`Rendered game did not become ready: ${error.message}`);
      else if (error.name === 'TargetClosedError' || !browser.isConnected()) throw infra(error);
      else renderErrors.push(`Capture/render defect: ${error.message}`);
    } finally {
      await page.close().catch(error => renderErrors.push(`Page close failed: ${error.message}`));
    }
    if (renderErrors.length) {
      console.error(`${name} view failed: ${renderErrors.join('; ')}`);
      exitCode = 1;
      break;
    }
    console.log(`Captured ${name}: ${path.join(output, `final-${name}.png`)}`);
  }
})().catch(error => {
  console.error(error);
  exitCode = error.exitCode || 1;
}).finally(async () => {
  if (browser) {
    try { await browser.close(); }
    catch (error) { console.error(`Browser close failed: ${error.message}`); exitCode ||= 75; }
  }
  process.exitCode = exitCode;
});
NODE
