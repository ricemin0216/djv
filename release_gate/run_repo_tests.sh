#!/usr/bin/env bash
set -euo pipefail
log() { printf '[policyguard-ci] %s\n' "$*"; }
log "djv: init json-schema-benchmark submodule; pin json-schema-test-suite to 2017 snapshot"
npm install --no-audit --no-fund
if [ -d node_modules/json-schema-benchmark/.git ]; then git -C node_modules/json-schema-benchmark submodule update --init --recursive || true; fi
rm -rf /tmp/jsts
git clone -q https://github.com/json-schema-org/JSON-Schema-Test-Suite.git /tmp/jsts
git -C /tmp/jsts checkout -q 583ecf9c3910c9836266c775f693401609eaf717
rm -rf node_modules/json-schema-test-suite
cp -r /tmp/jsts node_modules/json-schema-test-suite
npm run test:jasmine
npm run lint
if command -v syft >/dev/null 2>&1; then
  log "generating SBOM"
  syft dir:. -o cyclonedx-json=sbom.cdx.json
else
  log "syft not installed; SBOM step skipped"
fi
log "done"
