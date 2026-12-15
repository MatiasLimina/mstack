// Lógica pura del Chequeo anti-slop: sin navegador.
import { test } from 'node:test'
import assert from 'node:assert/strict'
import {
  analyze,
  contrastRatio,
  exitCode,
  isLargeText,
  parseArgs,
  resolveBackground,
} from '../../skills/design/design-studio/scripts/anti-slop.mjs'

const WHITE = [255, 255, 255, 1]
const BLACK = [0, 0, 0, 1]
const CLEAR = [0, 0, 0, 0]

// Hechos de una página sin ningún hallazgo; cada test cambia solo lo que prueba.
const clean = (over = {}) => ({
  consoleErrors: [],
  brokenImages: [],
  failedFonts: [],
  overflow: null,
  texts: [],
  interactiveCount: 0,
  hasFocusVisible: false,
  motionCount: 0,
  hasReducedMotion: false,
  fonts: ['Fraunces'],
  controls: [],
  groups: [],
  eyebrows: [],
  ...over,
})
const checks = (report) => report.technical.map((p) => p.check)
const signals = (report) => report.slop.map((s) => s.signal)

test('contraste WCAG: negro sobre blanco es 21:1 y #777 sobre blanco queda en 4.48:1', () => {
  assert.equal(contrastRatio(BLACK, WHITE).toFixed(2), '21.00')
  assert.equal(contrastRatio([119, 119, 119, 1], WHITE).toFixed(2), '4.48')
  assert.equal(contrastRatio([118, 118, 118, 1], WHITE).toFixed(2), '4.54')
})

test('contraste WCAG: un texto semitransparente se compone sobre su fondo', () => {
  // negro al 50 % sobre blanco se ve como gris ~#808080: 3.95:1
  assert.equal(contrastRatio([0, 0, 0, 0.5], WHITE).toFixed(2), '3.95')
})

test('texto grande: 24 px, o 18.66 px en negrita', () => {
  assert.equal(isLargeText(24, 400), true)
  assert.equal(isLargeText(19, 700), true)
  assert.equal(isLargeText(18, 400), false)
  assert.equal(isLargeText(18, 700), false)
})

test('fondo: sube por las capas transparentes hasta la primera opaca', () => {
  assert.deepEqual(resolveBackground([{ color: CLEAR, image: false }, { color: [10, 20, 30, 1], image: false }]), [10, 20, 30, 1])
})

test('fondo: sin ninguna capa opaca, el lienzo es blanco', () => {
  assert.deepEqual(resolveBackground([{ color: CLEAR, image: false }]), WHITE)
})

test('fondo: un gradiente o imagen antes de la capa opaca lo vuelve no medible', () => {
  assert.equal(resolveBackground([{ color: CLEAR, image: true }, { color: WHITE, image: false }]), null)
})

test('args: defaults con archivo y --out', () => {
  assert.deepEqual(parseArgs(['page.html', '--out', 'o']), { file: 'page.html', out: 'o', medium: 'web', allowFonts: [], strict: false })
})

test('args: medio, fuentes permitidas y estricto', () => {
  const a = parseArgs(['p.html', '--out', 'o', '--medium', 'mobile', '--allow-fonts', 'Inter, Space Grotesk', '--strict'])
  assert.equal(a.medium, 'mobile')
  assert.deepEqual(a.allowFonts, ['inter', 'space grotesk'])
  assert.equal(a.strict, true)
})

test('args: errores de uso', () => {
  assert.throws(() => parseArgs(['p.html']), /--out/)
  assert.throws(() => parseArgs(['--out', 'o']), /HTML/)
  assert.throws(() => parseArgs(['p.html', '--out', 'o', '--medium', 'tablet']), /medio/i)
  assert.throws(() => parseArgs(['p.html', '--out', 'o', '--zoom']), /--zoom/)
})

test('una página limpia no tiene hallazgos', () => {
  const r = analyze(clean(), { medium: 'web', allowFonts: [] })
  assert.deepEqual(r.technical, [])
  assert.deepEqual(r.slop, [])
})

test('técnico: consola, imágenes rotas y fuentes sin cargar', () => {
  const r = analyze(clean({ consoleErrors: ['boom'], brokenImages: ['x.png'], failedFonts: ['Fraunces'] }), { medium: 'web', allowFonts: [] })
  assert.deepEqual(checks(r).sort(), ['consola', 'fuente-sin-cargar', 'imagen-rota'])
})

test('técnico: overflow horizontal en 390 px solo cuenta en web', () => {
  const facts = clean({ overflow: { scrollWidth: 520, viewport: 390 } })
  assert.deepEqual(checks(analyze(facts, { medium: 'web', allowFonts: [] })), ['overflow-390'])
  assert.deepEqual(checks(analyze(facts, { medium: 'mobile', allowFonts: [] })), [])
})

test('técnico: contraste bajo AA según tamaño, y fondos no medibles se omiten', () => {
  const grey = [119, 119, 119, 1] // 4.48:1 sobre blanco
  const on = (layers, fontSize) => ({ text: 'Hola', color: grey, layers, fontSize, fontWeight: 400 })
  const r = analyze(clean({
    texts: [
      on([{ color: WHITE, image: false }], 16), // falla: normal < 4.5
      on([{ color: WHITE, image: false }], 28), // pasa: grande ≥ 3
      on([{ color: CLEAR, image: true }, { color: WHITE, image: false }], 16), // no medible
    ],
  }), { medium: 'web', allowFonts: [] })
  assert.deepEqual(checks(r), ['contraste'])
  assert.equal(r.technical[0].items.length, 1)
  assert.equal(r.technical[0].items[0].ratio, 4.48)
})

test('técnico: interactivos sin :focus-visible', () => {
  assert.deepEqual(checks(analyze(clean({ interactiveCount: 3 }), { medium: 'web', allowFonts: [] })), ['focus-visible'])
  assert.deepEqual(checks(analyze(clean({ interactiveCount: 3, hasFocusVisible: true }), { medium: 'web', allowFonts: [] })), [])
})

test('técnico: movimiento sin prefers-reduced-motion', () => {
  assert.deepEqual(checks(analyze(clean({ motionCount: 2 }), { medium: 'web', allowFonts: [] })), ['reduced-motion'])
  assert.deepEqual(checks(analyze(clean({ motionCount: 2, hasReducedMotion: true }), { medium: 'web', allowFonts: [] })), [])
})

test('slop: fuente por defecto, salvo que el brief la permita', () => {
  const facts = clean({ fonts: ['Inter', 'Fraunces'] })
  assert.deepEqual(signals(analyze(facts, { medium: 'web', allowFonts: [] })), ['fuente-por-defecto'])
  assert.deepEqual(signals(analyze(facts, { medium: 'web', allowFonts: ['inter'] })), [])
})

test('slop: genéricas como sans-serif o system-ui también cuentan como por defecto', () => {
  assert.deepEqual(signals(analyze(clean({ fonts: ['system-ui'] }), { medium: 'web', allowFonts: [] })), ['fuente-por-defecto'])
})

test('slop: controles de menos de 40×40 px', () => {
  const r = analyze(clean({ controls: [{ tag: 'button', text: 'x', w: 32, h: 32 }, { tag: 'button', text: 'ok', w: 44, h: 44 }] }), { medium: 'web', allowFonts: [] })
  assert.deepEqual(signals(r), ['area-tactil'])
  assert.equal(r.slop[0].items.length, 1)
})

test('slop: grilla monótona de tres o más tarjetas idénticas', () => {
  const card = { sig: 'div.card>h3+p+a', w: 300, h: 200 }
  const grid = (items) => clean({ groups: [{ container: 'section.features', items }] })
  assert.deepEqual(signals(analyze(grid([card, card, card]), { medium: 'web', allowFonts: [] })), ['grilla-monotona'])
  assert.deepEqual(signals(analyze(grid([card, card]), { medium: 'web', allowFonts: [] })), [])
  assert.deepEqual(signals(analyze(grid([card, card, { ...card, w: 620 }]), { medium: 'web', allowFonts: [] })), [])
  assert.deepEqual(signals(analyze(grid([card, card, { ...card, sig: 'div.card>img+h3' }]), { medium: 'web', allowFonts: [] })), [])
})

test('slop: flechas repetidas en botones o enlaces (tres o más)', () => {
  const c = (text) => ({ tag: 'a', text, w: 120, h: 44 })
  assert.deepEqual(signals(analyze(clean({ controls: [c('Ver más →'), c('Empezar →'), c('Leer ↗')] }), { medium: 'web', allowFonts: [] })), ['flechas'])
  assert.deepEqual(signals(analyze(clean({ controls: [c('Ver más →'), c('Empezar →'), c('Leer')] }), { medium: 'web', allowFonts: [] })), [])
})

test('slop: etiquetas en mayúsculas con tracking ancho repetidas sobre títulos', () => {
  const e = (over = {}) => ({ text: 'NUEVO', uppercase: true, trackingEm: 0.15, beforeHeading: true, ...over })
  assert.deepEqual(signals(analyze(clean({ eyebrows: [e(), e()] }), { medium: 'web', allowFonts: [] })), ['eyebrow'])
  assert.deepEqual(signals(analyze(clean({ eyebrows: [e()] }), { medium: 'web', allowFonts: [] })), [])
  assert.deepEqual(signals(analyze(clean({ eyebrows: [e(), e({ trackingEm: 0 })] }), { medium: 'web', allowFonts: [] })), [])
  assert.deepEqual(signals(analyze(clean({ eyebrows: [e(), e({ beforeHeading: false })] }), { medium: 'web', allowFonts: [] })), [])
})

test('código de salida: 0 con hallazgos; 1 solo en estricto con problemas técnicos', () => {
  const tech = { technical: [{ check: 'consola' }], slop: [] }
  const slop = { technical: [], slop: [{ signal: 'flechas' }] }
  assert.equal(exitCode(tech, { strict: false }), 0)
  assert.equal(exitCode(tech, { strict: true }), 1)
  assert.equal(exitCode(slop, { strict: true }), 0)
})
