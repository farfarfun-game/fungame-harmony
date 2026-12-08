#!/usr/bin/env node
import fs from 'node:fs'
import path from 'node:path'

const root = path.resolve(import.meta.dirname, '..')
const required = [
  'AppScope/app.json5',
  'AppScope/resources/base/media/app_icon.png',
  'AppScope/resources/base/element/string.json',
  'build-profile.json5',
  'oh-package.json5',
  'hvigorfile.ts',
  'entry/hvigorfile.ts',
  'entry/oh-package.json5',
  'entry/build-profile.json5',
  'entry/src/main/module.json5',
  'entry/src/main/resources/base/profile/main_pages.json',
  'entry/src/main/resources/base/element/string.json',
  'entry/src/main/resources/base/element/color.json',
  'entry/src/main/resources/base/media/icon.png',
  'entry/src/main/cpp/CMakeLists.txt',
  'entry/src/main/cpp/napi_init.cpp',
  'entry/src/main/cpp/types/libfungame_napi/index.d.ts',
  'entry/src/main/ets/entryability/EntryAbility.ets',
  'entry/src/main/ets/core/OfflineBundleStore.ets',
  'entry/src/main/ets/native/RustCoreBridge.ets',
  'entry/src/main/ets/pages/Index.ets',
]

for (const rel of required) {
  const full = path.join(root, rel)
  if (!fs.existsSync(full)) {
    throw new Error(`Missing Pure HarmonyOS shell file: ${rel}`)
  }
}

const buildProfile = fs.readFileSync(path.join(root, 'entry/build-profile.json5'), 'utf8')
if (!buildProfile.includes('externalNativeOptions') || !buildProfile.includes('CMakeLists.txt')) {
  throw new Error('entry/build-profile.json5 must configure externalNativeOptions for N-API CMakeLists.txt')
}

const indexSrc = fs.readFileSync(path.join(root, 'entry/src/main/ets/pages/Index.ets'), 'utf8')
if (!indexSrc.includes('PersistentStorage.persistProp') || !indexSrc.includes('@StorageLink')) {
  throw new Error('Index.ets must persist offline progression via PersistentStorage.persistProp + @StorageLink')
}

console.log(`Pure HarmonyOS ArkUI + N-API shell structure verified (${required.length} required files + persistence OK).`)
