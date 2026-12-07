import { execFileSync } from 'node:child_process'
import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..')
const monorepoRoot = path.resolve(root, '../..')

// 1. Sync C-ABI header from fungame-game-core
const headerCandidates = [
  path.join(monorepoRoot, 'packages/fungame-game-core/dist/native/fungame_core.h'),
  path.join(monorepoRoot, 'packages/fungame-game-core/crates/fungame-wasm/include/fungame_core.h'),
]
const headerSrc = headerCandidates.find((p) => fs.existsSync(p))
if (headerSrc) {
  const dst = path.join(root, 'entry/src/main/cpp/include/fungame_core.h')
  fs.mkdirSync(path.dirname(dst), { recursive: true })
  fs.copyFileSync(headerSrc, dst)
  console.log(`Synced fungame_core.h -> ${dst}`)
}

// 2. Sync OHOS arm64-v8a / host .so if available
const ohosSo = path.join(monorepoRoot, 'packages/fungame-game-core/dist/native/aarch64-unknown-linux-ohos/libfungame_core.so')
if (fs.existsSync(ohosSo)) {
  const dst = path.join(root, 'entry/libs/arm64-v8a/libfungame_core.so')
  fs.mkdirSync(path.dirname(dst), { recursive: true })
  fs.copyFileSync(ohosSo, dst)
  console.log(`Synced OHOS libfungame_core.so -> ${dst}`)
}

// 3. Export offline activity bundles into rawfile/offline/
const exportScript = path.join(monorepoRoot, 'apps/fungame-api/scripts/export_offline_bundles.py')
const offlineDst = path.join(root, 'entry/src/main/resources/rawfile/offline')
if (fs.existsSync(exportScript)) {
  const pyBin =
    process.env.PYTHON_BIN ||
    (fs.existsSync('/home/bingtao/opt/py312/bin/python3')
      ? '/home/bingtao/opt/py312/bin/python3'
      : 'python3')
  execFileSync(pyBin, [exportScript, '--out', offlineDst], {
    cwd: monorepoRoot,
    stdio: 'inherit',
  })
}
