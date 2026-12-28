// O modelo roda em um Web Worker (proxy), fora da thread da interface.
// Várias threads só existem com isolamento de origem (cabeçalhos COOP/COEP).
if (self.ort) {
  ort.env.wasm.wasmPaths = new URL('ort/', document.baseURI).href;
  ort.env.wasm.proxy = true;
  ort.env.wasm.numThreads = self.crossOriginIsolated
    ? Math.min(4, navigator.hardwareConcurrency || 1)
    : 1;
}
