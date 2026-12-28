//! Núcleo de imagem do ScreenPlayStore.
//!
//! Uma única interface C, usada por `dart:ffi` no nativo e por um Web Worker
//! na web. Os números vêm em `params` e os pixels em `data`.

#![allow(clippy::chunks_exact_to_as_chunks)] // mais legível nos laços por pixel

mod color;
mod ops;

use std::slice;

fn le_f32(d: &[u8]) -> Vec<f32> {
    d.chunks_exact(4).map(|b| f32::from_le_bytes([b[0], b[1], b[2], b[3]])).collect()
}

fn le_bytes_f64(v: impl IntoIterator<Item = f64>) -> Vec<u8> {
    v.into_iter().flat_map(f64::to_le_bytes).collect()
}

fn boxes(list: Vec<ops::Box2>) -> Vec<u8> {
    le_bytes_f64(list.into_iter().flat_map(|b| {
        [b.x as f64, b.y as f64, b.w as f64, b.h as f64, b.count as f64, b.score]
    }))
}

/// Executa uma operação. `None` quando os argumentos não são válidos.
pub fn run(op: u32, p: &[f64], d: &[u8]) -> Option<Vec<u8>> {
    let n = |i: usize| p.get(i).map(|v| *v as usize);
    let (w, h) = (n(0)?, n(1)?);
    let pixels = w.checked_mul(h).filter(|v| *v > 0)?;
    // 1 byte por ponto na máscara e 4 no restante (RGBA ou f32).
    if d.len() != pixels.checked_mul(if op == 3 { 1 } else { 4 })? {
        return None;
    }
    match op {
        0 => {
            let (dw, dh) = (n(2)?, n(3)?);
            (dw > 0 && dh > 0).then(|| ops::resize(d, w, h, dw, dh))
        }
        1 => Some(le_bytes_f64(
            ops::palette(d, n(2)?).into_iter().flat_map(|(c, weight)| [c as f64, weight]),
        )),
        2 => Some(ops::edge_mask(d, w, h, p.get(2)?.clamp(0.0, 255.0) as u8)),
        3 => Some(boxes(ops::components(d, w, h, n(2)?, None))),
        4 => Some(boxes(ops::text_boxes(&le_f32(d), w, h, *p.get(2)?, *p.get(3)?))),
        5 => {
            let t = ops::Tensor {
                x: n(2)?,
                y: n(3)?,
                w: n(4)?,
                h: n(5)?,
                out_w: n(6)?,
                out_h: n(7)?,
                mean: p.get(8..11)?.try_into().ok()?,
                std: p.get(11..14)?.try_into().ok()?,
            };
            let valid = t.w > 0 && t.h > 0 && t.out_w > 0 && t.out_h > 0;
            if !valid || t.x + t.w > w || t.y + t.h > h {
                return None;
            }
            Some(ops::tensor(d, w, &t).into_iter().flat_map(f32::to_le_bytes).collect())
        }
        6 => ops::png(d, w, h, *p.get(2)? as u32, (*p.get(3)? as u32).clamp(1, 9)),
        7 => ops::jpeg(d, w, h, *p.get(2)? as u32, p.get(3)?.clamp(1.0, 100.0) as u8),
        _ => None,
    }
}

/// Reserva `len` bytes. Devolva com [`image_core_free`].
#[unsafe(no_mangle)]
pub extern "C" fn image_core_alloc(len: usize) -> *mut u8 {
    Box::into_raw(vec![0u8; len].into_boxed_slice()) as *mut u8
}

/// # Safety
/// `ptr` e `len` precisam vir de [`image_core_alloc`] ou [`image_core_run`].
#[unsafe(no_mangle)]
pub unsafe extern "C" fn image_core_free(ptr: *mut u8, len: usize) {
    if !ptr.is_null() {
        drop(unsafe { Box::from_raw(std::ptr::slice_from_raw_parts_mut(ptr, len)) });
    }
}

/// Devolve o resultado e grava o tamanho em `out_len`; nulo em caso de falha.
///
/// # Safety
/// Os ponteiros precisam ser válidos para os tamanhos informados.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn image_core_run(
    op: u32,
    params: *const u8,
    params_len: usize,
    data: *const u8,
    data_len: usize,
    out_len: *mut usize,
) -> *mut u8 {
    let (p, d) = unsafe {
        (slice::from_raw_parts(params, params_len * 8), slice::from_raw_parts(data, data_len))
    };
    // Lidos byte a byte: a memória recebida não garante alinhamento de f64.
    let p: Vec<f64> =
        p.chunks_exact(8).map(|b| f64::from_le_bytes(b.try_into().unwrap())).collect();
    // Um pânico não pode atravessar a fronteira C.
    let result = std::panic::catch_unwind(|| run(op, &p, d)).ok().flatten();
    match result {
        Some(v) => {
            unsafe { out_len.write_unaligned(v.len()) };
            Box::into_raw(v.into_boxed_slice()) as *mut u8
        }
        None => std::ptr::null_mut(),
    }
}

#[cfg(test)]
mod tests {
    use super::run;

    #[test]
    fn argumentos_invalidos_nao_derrubam() {
        let px = [0u8; 16];
        assert!(run(0, &[2.0, 2.0, 1.0, 1.0], &px).is_some());
        assert!(run(0, &[2.0, 2.0], &px).is_none());
        assert!(run(0, &[3.0, 2.0, 1.0, 1.0], &px).is_none());
        assert!(run(0, &[2.0, 2.0, 0.0, 1.0], &px).is_none());
        assert!(run(99, &[2.0, 2.0], &px).is_none());
        let t = [2.0, 2.0, 1.0, 0.0, 2.0, 2.0, 4.0, 4.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0];
        assert!(run(5, &t, &px).is_none(), "recorte fora da imagem");
    }

    #[test]
    fn png_sai_em_rgb() {
        let png = run(6, &[2.0, 2.0, 0xffffffffu32 as f64, 6.0], &[128u8; 16]).unwrap();
        assert_eq!((png[24], png[25]), (8, 2));
    }
}
