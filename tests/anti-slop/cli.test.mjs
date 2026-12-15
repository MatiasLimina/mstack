// CLI del Chequeo anti-slop de punta a punta. Las pruebas que renderizan necesitan
// Chromium local (Chrome, Edge, Brave o CHROME_PATH); sin él se saltean con aviso.
import { test } from 'node:test'
import assert from 'node:assert/strict'
import { spawnSync } from 'node:child_process'
import { existsSync, mkdtempSync, readFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { findChrome } from '../../skills/design/design-studio/scripts/anti-slop.mjs'

const HERE = dirname(fileURLToPath(import.meta.url))
const SCRIPT = join(HERE, '../../skills/design/design-studio/scripts/anti-slop.mjs')
const fixture = (name) => join(HERE, 'fixtures', name)

const browser = findChrome()
const skip = browser ? false : 'sin Chromium local (instalá Chrome/Edge o definí CHROME_PATH)'
if (!browser) console.warn(`AVISO: ${skip}; se saltean las pruebas de navegador del Chequeo anti-slop.`)

function cli(args, env = {}) {
  const r = spawnSync(process.execPath, [SCRIPT, ...args], { encoding: 'utf8', env: { ...process.env, ...env }, timeout: 120_000 })
  return { code: r.status, stdout: r.stdout, stderr: r.stderr }
}
const outDir = () => mkdtempSync(join(tmpdir(), 'anti-slop-test-'))
const report = (out) => JSON.parse(readFileSync(join(out, 'anti-slop.json'), 'utf8'))
// Ancho de un PNG: bytes 16-19 del encabezado IHDR.
const pngWidth = (file) => readFileSync(file).readUInt32BE(16)
const checks = (r) => r.technical.map((p) => p.check).sort()
const signals = (r) => r.slop.map((s) => s.signal).sort()

test('uso: sin --out sale con error de uso', () => {
  const r = cli([fixture('clean.html')])
  assert.equal(r.code, 2)
  assert.match(r.stderr, /--out/)
})

test('uso: archivo inexistente sale con error', () => {
  const r = cli([fixture('no-existe.html'), '--out', outDir()])
  assert.equal(r.code, 2)
  assert.match(r.stderr, /No existe/)
})

test('ejecución: un navegador que no arranca sale con error de ejecución', () => {
  // Node no es un navegador: el chequeo no puede renderizar y no debe colgarse.
  const r = cli([fixture('clean.html'), '--out', outDir()], { CHROME_PATH: process.execPath })
  assert.equal(r.code, 3)
  assert.match(r.stderr, /navegador/)
})

test('web: prototipo limpio, dos capturas y reporte sin hallazgos', { skip }, () => {
  const out = outDir()
  const r = cli([fixture('clean.html'), '--out', out])
  assert.equal(r.code, 0, r.stderr)
  assert.equal(pngWidth(join(out, 'web-1280.png')), 1280)
  assert.equal(pngWidth(join(out, 'web-390.png')), 390)
  const rep = report(out)
  assert.deepEqual(rep.technical, [], 'el texto claro sobre gradiente no se mide')
  assert.deepEqual(rep.slop, [])
  assert.match(r.stdout, /Problemas técnicos \(0\)/)
  assert.match(r.stdout, /Señales de AI slop \(0\)/)
})

test('web: prototipo con problemas los separa en dos bloques y sale 0', { skip }, () => {
  const out = outDir()
  const r = cli([fixture('sloppy.html'), '--out', out])
  assert.equal(r.code, 0, r.stderr)
  const rep = report(out)
  assert.deepEqual(checks(rep), ['consola', 'contraste', 'focus-visible', 'fuente-sin-cargar', 'imagen-rota', 'overflow-390', 'reduced-motion'])
  assert.deepEqual(signals(rep), ['area-tactil', 'eyebrow', 'flechas', 'fuente-por-defecto', 'grilla-monotona'])
  const contrast = rep.technical.find((p) => p.check === 'contraste').items
  assert.deepEqual(contrast.map((c) => [c.color, c.background, c.ratio]), [['#aaaaaa', '#ffffff', 2.32]])
  const lines = r.stdout.split('\n')
  const tech = lines.findIndex((l) => l.startsWith('Problemas técnicos (7)'))
  const slop = lines.findIndex((l) => l.startsWith('Señales de AI slop (5)'))
  assert.ok(tech >= 0 && slop > tech, r.stdout)
})

test('estricto: con problemas técnicos sale distinto de 0, sin ellos sale 0', { skip }, () => {
  assert.equal(cli([fixture('sloppy.html'), '--out', outDir(), '--strict']).code, 1)
  assert.equal(cli([fixture('clean.html'), '--out', outDir(), '--strict']).code, 0)
})

test('fuentes permitidas: la fuente pedida por el brief no es señal', { skip }, () => {
  const out = outDir()
  assert.equal(cli([fixture('sloppy.html'), '--out', out, '--allow-fonts', 'Inter']).code, 0)
  assert.ok(!signals(report(out)).includes('fuente-por-defecto'))
})

test('mobile: marcos lado a lado sin falso overflow y captura del marco completo', { skip }, () => {
  const out = outDir()
  const r = cli([fixture('mobile-frames.html'), '--out', out, '--medium', 'mobile'])
  assert.equal(r.code, 0, r.stderr)
  assert.deepEqual(report(out).technical, [])
  assert.ok(pngWidth(join(out, 'mobile-marco.png')) >= 2 * 410, 'entran los dos marcos')
  assert.ok(!existsSync(join(out, 'web-390.png')))
})

test('mobile: el mismo prototipo inspeccionado como web sí desborda en 390 px', { skip }, () => {
  const out = outDir()
  cli([fixture('mobile-frames.html'), '--out', out])
  assert.deepEqual(checks(report(out)), ['overflow-390'])
})

test('desktop: una sola captura en 1280', { skip }, () => {
  const out = outDir()
  assert.equal(cli([fixture('clean.html'), '--out', out, '--medium', 'desktop']).code, 0)
  assert.equal(pngWidth(join(out, 'desktop-1280.png')), 1280)
  assert.ok(!existsSync(join(out, 'web-390.png')))
  assert.deepEqual(report(out).screenshots, ['desktop-1280.png'])
})
