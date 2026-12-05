// 把皇帝成长计划 1.3.2 上传到商城并送审（CN）
//   node huangdi-simulator/tools/store-submit-huangdi.mjs [--dry] [--no-submit]
import fs from 'node:fs'
import path from 'node:path'
import crypto from 'node:crypto'

const ROOT = 'D:/workspace/XTApp AI'
const APP_DIR = path.join(ROOT, 'huangdi-simulator/project-files')
const ART_DIR = path.join(ROOT, 'huangdi-simulator/store-assets')
const BASE = 'https://xtapp-ai-dev.xteink.cn'
const TOKEN = JSON.parse(fs.readFileSync(path.join(ROOT, 'tools/store-state-cn.json'), 'utf8')).token
const args = process.argv.slice(2)
const DRY = args.includes('--dry')
const NO_SUBMIT = args.includes('--no-submit')
const NO_SHOTS = args.includes('--no-shots')

const H = { Authorization: `Bearer ${TOKEN}`, Accept: 'application/json', 'Content-Type': 'application/json' }
const api = async (p, method = 'GET', body) => {
  const r = await fetch(BASE + p, { method, headers: H, ...(body ? { body: JSON.stringify(body) } : {}) })
  const t = await r.text()
  if (!r.ok) throw new Error(`${method} ${p} -> ${r.status} ${t.slice(0, 500)}`)
  return t ? JSON.parse(t) : null
}
const dataUrl = (f) => `data:${f.endsWith('.png') ? 'image/png' : 'image/jpeg'};base64,${fs.readFileSync(f).toString('base64')}`

const manifest = JSON.parse(fs.readFileSync(path.join(APP_DIR, 'manifest.json'), 'utf8'))
manifest.display_name = '皇帝成长计划'

const files = {}
const walk = (dir) => {
  for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
    const p = path.join(dir, e.name)
    if (e.isDirectory()) { if (e.name !== 'assets') walk(p) }
    else if (/\.(lua|json)$/.test(e.name)) files[path.relative(APP_DIR, p).split(path.sep).join('/')] = fs.readFileSync(p, 'utf8')
  }
}
walk(APP_DIR)

const assets = []
for (const f of fs.readdirSync(path.join(APP_DIR, 'assets')).filter((n) => n.endsWith('.xic'))) {
  const buf = fs.readFileSync(path.join(APP_DIR, 'assets', f))
  assets.push({
    key: f.replace(/\.xic$/, ''), bpp: buf.readUInt8(10),
    width: buf.readUInt16LE(4), height: buf.readUInt16LE(6),
    contentHash: crypto.createHash('sha256').update(buf).digest('hex'),
    process: {}, raw: null, xic: { data: buf.toString('base64'), mimeType: 'application/octet-stream' },
  })
}
const assetRefs = {}
for (const a of assets) { const { xic, ...rest } = a; assetRefs[a.key] = rest }

const coverFile = path.join(ART_DIR, 'cover-1200x675.jpg')
const presentation = { storeCover: { blob: { data: fs.readFileSync(coverFile).toString('base64') }, mime: 'image/jpeg' } }

const pid = '90669e2b-9460-4015-b177-29a8e0a31aa9' // 复用 1.2.2 的 listing，避免重复商品
const snapshot = {
  schema: 'xtapp-cloud-workspace', schemaVersion: 1,
  project: {
    id: pid, name: manifest.display_name, manifest, files, folders: [], category: 'game',
    device: 'x4_pro', assetRefs, presentation, template: null, agentConfig: null, conversation: null,
  },
  assets, presentation,
}

const SUBTITLE = '每月一道折子，治国·后宫·军国'
const DESCRIPTION = [
  '你是十六岁的新君，承平元年登基。国库空虚，边患未平，百官各怀心思。',
  '每月一道折子：黄河决口、赤地千里、两党相攻、后宫选秀、臣僚任免。每一次批红都要拿银两、粮草、民心去换。',
  '六维定国运，秋收定粮草。撑过十年，史官自有评说；撑不过，就是九种结局之一。',
  '· 40 道事件折子，选项各有代价',
  '· 8 位妃嫔、10 位大臣，各有独立立绘与画像页',
  '· 诏令、科举、征伐、和亲、立储，横屏 800×480，单机自动存档',
].join('\n')
const GAMEPLAY = '上下选折子，中间键批红，左右切页签；触屏可直接点选。每月批阅、结算、入下月。'

console.log('files', Object.keys(files).length, 'assets', assets.length, 'pid', pid)
if (DRY) process.exit(0)

const created = await api(`/api/workspaces/${pid}`, 'PUT', {
  snapshot, name: manifest.display_name, baseHash: '', force: true,
  runId: `save:${pid}:publish-${Date.now()}`,
})
console.log('workspace ok', JSON.stringify(created).slice(0, 120))

await api(`/api/me/merchant/projects/${pid}`, 'PUT', {
  title: manifest.display_name, slug: '', subtitle: SUBTITLE, description: DESCRIPTION,
  category: 'game', releaseVersion: manifest.version,
  releaseNotes: '1.3.9：改名为《当皇帝那些年》；诏令详情不再压框；左栏六维加中文标签；全部小图标改为 AI 生图重绘。',
  reviewNote: '单机应用，无联网；素材与文案已自检。',
  gameplay: GAMEPLAY, releaseMode: 'public', languages: ['zh-CN'],
  devices: ['ESP32S3_X4_CLA', 'ESP32S3_X4_TL'],
})
console.log('draft ok')

const uploads = [
  ['icon', path.join(ART_DIR, 'icon-512.png')],
  ['cover', coverFile],
]
if (!NO_SHOTS) {
  uploads.push(
    ['screenshot', path.join(ART_DIR, 'screenshot-1.jpg')],
    ['screenshot', path.join(ART_DIR, 'screenshot-2.jpg')],
    ['screenshot', path.join(ART_DIR, 'screenshot-3.jpg')],
  )
}
for (const [kind, f] of uploads) {
  const r = await fetch(`${BASE}/api/me/merchant/projects/${pid}/assets`, {
    method: 'POST', headers: H, body: JSON.stringify({ kind, mime: f.endsWith('.png') ? 'image/png' : 'image/jpeg', data: dataUrl(f) }),
  })
  console.log('asset', kind, path.basename(f), r.status, r.ok ? '' : (await r.text()).slice(0, 160))
}

try {
  const di = await api('/api/me/device-icons', 'POST', { title: '皇帝成长计划' })
  console.log('device-icons', JSON.stringify(di).slice(0, 120))
} catch (e) { console.log('device-icons fail', String(e).slice(0, 160)) }

if (NO_SUBMIT) {
  const mp = await api(`/api/me/merchant/projects/${pid}`)
  console.log('draft now', JSON.stringify(mp.draft).slice(0, 400))
} else {
  const sub = await api(`/api/me/merchant/projects/${pid}/submissions`, 'POST', {})
  console.log('SUBMITTED', JSON.stringify({ status: sub.workStatus, no: sub.listing?.publicNo, path: sub.listing?.pagePath }))
}
