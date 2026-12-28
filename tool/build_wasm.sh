#!/bin/sh
# Recompila o núcleo Rust para a web. O resultado fica versionado em web/.
set -e
cd "$(dirname "$0")/../rust"
cargo build --release --target wasm32-unknown-unknown
cp target/wasm32-unknown-unknown/release/image_core.wasm ../web/image_core/
ls -l ../web/image_core/image_core.wasm
