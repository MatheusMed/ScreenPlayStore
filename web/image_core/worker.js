// Executa o núcleo em Rust (rust/src/lib.rs) fora da thread da interface.
let core;

async function load() {
  const response = await fetch('image_core.wasm');
  if (!response.ok) throw new Error(`image_core.wasm: ${response.status}`);
  const module = await WebAssembly.compile(await response.arrayBuffer());
  return async () => (await WebAssembly.instantiate(module, {})).exports;
}

const instantiate = load();

function run(op, params, data) {
  const { memory, image_core_alloc, image_core_free, image_core_run } = core;
  const numbers = new Uint8Array(params.buffer, params.byteOffset, params.byteLength);
  const p = image_core_alloc(numbers.length);
  const d = image_core_alloc(data.length);
  const n = image_core_alloc(4);
  // A memória pode crescer a cada alocação: a visão é refeita antes do uso.
  new Uint8Array(memory.buffer).set(numbers, p);
  new Uint8Array(memory.buffer).set(data, d);
  const out = image_core_run(op, p, params.length, d, data.length, n);
  let result = null;
  if (out) {
    const length = new DataView(memory.buffer).getUint32(n, true);
    result = new Uint8Array(memory.buffer).slice(out, out + length);
    image_core_free(out, length);
  }
  image_core_free(p, numbers.length);
  image_core_free(d, data.length);
  image_core_free(n, 4);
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
