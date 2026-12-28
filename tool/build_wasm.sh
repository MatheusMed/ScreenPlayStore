#!/bin/sh
# Recompila o núcleo Rust para a web. O resultado fica versionado em web/.
set -e
cd "$(dirname "$0")/../rust"
cargo build --release --target wasm32-unknown-unknown
cp target/wasm32-unknown-unknown/release/vitrine_core.wasm ../web/vitrine_core/
ls -l ../web/vitrine_core/vitrine_core.wasm
