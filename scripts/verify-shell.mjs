import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..')
const required = [
  'AppScope/app.json5',
  'build-profile.json5',
  'oh-package.json5',
  'hvigorfile.ts',
  'entry/src/main/module.json5',
  'entry/src/main/cpp/CMakeLists.txt',
  'entry/src/main/cpp/napi_init.cpp',
  'entry/src/main/cpp/types/libfungame_napi/index.d.ts',
  'entry/src/main/ets/entryability/EntryAbility.ets',
  'entry/src/main/ets/native/RustCoreBridge.ets',
  'entry/src/main/ets/pages/Index.ets',
]
for (const rel of required) {
  const full = path.join(root, rel)
  if (!fs.existsSync(full)) {
    throw new Error(`Missing required Pure HarmonyOS file: ${rel}`)
  }
}
console.log(`fungame-harmony pure ArkUI + .so shell verified (${required.length} files OK)`)
