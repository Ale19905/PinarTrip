import { spawnSync } from 'node:child_process'

for (const cwd of [
  'packages/pinartrip_domain', 'packages/pinartrip_data', 'packages/pinartrip_ui',
  'apps/passenger', 'apps/driver',
]) {
  console.log(cwd)
  for (const cmd of [
    'flutter pub get --offline',
    'dart format --output=none --set-exit-if-changed lib test',
    'flutter analyze --no-pub',
    'flutter test --no-pub --reporter expanded test',
  ]) {
    const result = spawnSync(cmd, { cwd, shell: true, stdio: 'inherit' })
    if (result.status !== 0) process.exitCode = 1
  }
}
