// Executa o núcleo em Rust (rust/src/lib.rs) fora da thread da interface.
let core;

async function load() {
  const response = await fetch('vitrine_core.wasm');
  if (!response.ok) throw new Error(`vitrine_core.wasm: ${response.status}`);
  const module = await WebAssembly.compile(await response.arrayBuffer());
  return async () => (await WebAssembly.instantiate(module, {})).exports;
}

const instantiate = load();

function run(op, params, data) {
  const { memory, vitrine_alloc, vitrine_free, vitrine_run } = core;
  const numbers = new Uint8Array(params.buffer, params.byteOffset, params.byteLength);
  const p = vitrine_alloc(numbers.length);
  const d = vitrine_alloc(data.length);
  const n = vitrine_alloc(4);
  // A memória pode crescer a cada alocação: a visão é refeita antes do uso.
  new Uint8Array(memory.buffer).set(numbers, p);
  new Uint8Array(memory.buffer).set(data, d);
  const out = vitrine_run(op, p, params.length, d, data.length, n);
  let result = null;
  if (out) {
    const length = new DataView(memory.buffer).getUint32(n, true);
    result = new Uint8Array(memory.buffer).slice(out, out + length);
    vitrine_free(out, length);
  }
  vitrine_free(p, numbers.length);
  vitrine_free(d, data.length);
  vitrine_free(n, 4);
  return result;
}

const start = instantiate
  .then(async (create) => {
    core = await create();
    postMessage({ id: -1 });
  })
  .catch(() => postMessage({ id: -2 }));

onmessage = async ({ data: { id, op, params, data } }) => {
  await start;
  let out = null;
  try {
    out = run(op, params, data);
  } catch {
    // Depois de uma falha a memória do módulo não é confiável.
    core = await (await instantiate)();
  }
  postMessage({ id, out }, out ? [out.buffer] : []);
};
