//! Operações por pixel. Espelham `pixel_ops.dart`; os testes de contrato em
//! `test/imaging` comparam as duas versões.

use std::io::Write;

use crate::color::Lab;

pub fn resize(s: &[u8], sw: usize, sh: usize, dw: usize, dh: usize) -> Vec<u8> {
    if (sw, sh) == (dw, dh) {
        return s.to_vec();
    }
    if dw <= sw && dh <= sh { area(s, sw, sh, dw, dh) } else { bilinear(s, sw, sh, dw, dh) }
}

fn area(s: &[u8], sw: usize, sh: usize, dw: usize, dh: usize) -> Vec<u8> {
    let mut out = vec![0u8; dw * dh * 4];
    let cols: Vec<(usize, usize)> = (0..dw)
        .map(|x| {
            let a = x * sw / dw;
            (a, ((x + 1) * sw / dw).max(a + 1))
        })
        .collect();
    let mut sums = vec![[0u32; 4]; dw];
    for (y, line) in out.chunks_exact_mut(dw * 4).enumerate() {
        let y0 = y * sh / dh;
        let y1 = ((y + 1) * sh / dh).max(y0 + 1);
        sums.fill([0; 4]);
        for row in s[y0 * sw * 4..y1 * sw * 4].chunks_exact(sw * 4) {
            for (sum, &(x0, x1)) in sums.iter_mut().zip(&cols) {
                for px in row[x0 * 4..x1 * 4].chunks_exact(4) {
                    for k in 0..4 {
                        sum[k] += px[k] as u32;
                    }
                }
            }
        }
        for ((px, sum), &(x0, x1)) in line.chunks_exact_mut(4).zip(&sums).zip(&cols) {
            let n = ((y1 - y0) * (x1 - x0)) as u32;
            for k in 0..4 {
                px[k] = ((sum[k] + n / 2) / n) as u8;
            }
        }
    }
    out
}

fn bilinear(s: &[u8], sw: usize, sh: usize, dw: usize, dh: usize) -> Vec<u8> {
    let axis = |d: usize, dn: usize, sn: usize| {
        let f = ((d as f64 + 0.5) * sn as f64 / dn as f64 - 0.5).clamp(0.0, sn as f64 - 1.0);
        let i = f as usize;
        (i, (i + 1).min(sn - 1), (f - i as f64) as f32)
    };
    let cols: Vec<_> = (0..dw).map(|x| axis(x, dw, sw)).collect();
    let mut out = vec![0u8; dw * dh * 4];
    for (y, line) in out.chunks_exact_mut(dw * 4).enumerate() {
        let (y0, y1, ty) = axis(y, dh, sh);
        let top = &s[y0 * sw * 4..][..sw * 4];
        let bottom = &s[y1 * sw * 4..][..sw * 4];
        for (px, &(x0, x1, tx)) in line.chunks_exact_mut(4).zip(&cols) {
            for k in 0..4 {
                let mix = |r: &[u8]| {
                    let a = r[x0 * 4 + k] as f32;
                    a + (r[x1 * 4 + k] as f32 - a) * tx
                };
                let (a, b) = (mix(top), mix(bottom));
                px[k] = (a + (b - a) * ty + 0.5) as u8;
            }
        }
    }
    out
}

/// Pares (cor ARGB, peso), da mais para a menos frequente.
pub fn palette(d: &[u8], colors: usize) -> Vec<(u32, f64)> {
    let mut hist = vec![[0u64; 4]; 4096];
    for p in d.chunks_exact(4) {
        let k = (p[0] as usize >> 4) << 8 | (p[1] as usize >> 4) << 4 | p[2] as usize >> 4;
        let h = &mut hist[k];
        h[0] += p[0] as u64;
        h[1] += p[1] as u64;
        h[2] += p[2] as u64;
        h[3] += 1;
    }
    let bins: Vec<(Lab, f64)> = hist
        .iter()
        .filter(|h| h[3] > 0)
        .map(|h| {
            let n = h[3] as f64;
            let mean = |k: usize| (h[k] as f64 / n).round();
            (Lab::from_rgb(mean(0), mean(1), mean(2)), n)
        })
        .collect();
    if bins.is_empty() {
        return vec![];
    }
    let total: f64 = bins.iter().map(|b| b.1).sum();

    let mut first = 0;
    for i in 1..bins.len() {
        if bins[i].1 > bins[first].1 {
            first = i;
        }
    }
    let mut centers = vec![bins[first].0];
    while centers.len() < colors.min(bins.len()) {
        let mut best: Option<(f64, usize)> = None;
        for (i, (lab, n)) in bins.iter().enumerate() {
            let near = centers.iter().map(|c| c.distance(*lab)).fold(f64::INFINITY, f64::min);
            let score = near * (n / total).sqrt();
            if near > 0.02 && best.is_none_or(|b| score > b.0) {
                best = Some((score, i));
            }
        }
        match best {
            Some((_, i)) => centers.push(bins[i].0),
            None => break,
        }
    }

    let mut weights = vec![0.0; centers.len()];
    for _ in 0..12 {
        weights.fill(0.0);
        let mut sum = vec![[0.0f64; 3]; centers.len()];
        for (lab, n) in &bins {
            let (mut at, mut near) = (0, f64::INFINITY);
            for (i, c) in centers.iter().enumerate() {
                let dist = c.distance(*lab);
                if dist < near {
                    (at, near) = (i, dist);
                }
            }
            weights[at] += n;
            sum[at][0] += lab.l * n;
            sum[at][1] += lab.a * n;
            sum[at][2] += lab.b * n;
        }
        for ((c, s), w) in centers.iter_mut().zip(&sum).zip(&weights) {
            if *w > 0.0 {
                *c = Lab { l: s[0] / w, a: s[1] / w, b: s[2] / w };
            }
        }
    }
    let mut out: Vec<(u32, f64)> = centers
        .iter()
        .zip(&weights)
        .filter(|(_, w)| **w > 0.0)
        .map(|(c, w)| (c.to_argb(), w / total))
        .collect();
    out.sort_by(|a, b| b.1.total_cmp(&a.1).then(a.0.cmp(&b.0)));
    out
}

pub fn edge_mask(d: &[u8], w: usize, h: usize, threshold: u8) -> Vec<u8> {
    let mut out = vec![0u8; w * h];
    let diff = |a: usize, b: usize| (0..3).map(|k| d[a + k].abs_diff(d[b + k])).max().unwrap();
    for y in 0..h {
        for x in 0..w {
            let i = (y * w + x) * 4;
            let right = if x + 1 < w { diff(i, i + 4) } else { 0 };
            let below = if y + 1 < h { diff(i, i + w * 4) } else { 0 };
            out[y * w + x] = (right.max(below) >= threshold) as u8;
        }
    }
    out
}

pub struct Box2 {
    pub x: usize,
    pub y: usize,
    pub w: usize,
    pub h: usize,
    pub count: usize,
    pub score: f64,
}

pub fn components(
    mask: &[u8],
    w: usize,
    h: usize,
    min_count: usize,
    values: Option<&[f32]>,
) -> Vec<Box2> {
    let mut seen = vec![false; w * h];
    let mut stack = Vec::new();
    let mut out = Vec::new();
    for start in 0..w * h {
        if mask[start] == 0 || seen[start] {
            continue;
        }
        let (mut l, mut t, mut r, mut b, mut n, mut sum) = (w, h, 0, 0, 0usize, 0.0f64);
        seen[start] = true;
        stack.push(start);
        while let Some(p) = stack.pop() {
            let (x, y) = (p % w, p / w);
            n += 1;
            if let Some(v) = values {
                sum += v[p] as f64;
            }
            (l, r, t, b) = (l.min(x), r.max(x), t.min(y), b.max(y));
            for ny in y.saturating_sub(1)..(y + 2).min(h) {
                for nx in x.saturating_sub(1)..(x + 2).min(w) {
                    let q = ny * w + nx;
                    if mask[q] != 0 && !seen[q] {
                        seen[q] = true;
                        stack.push(q);
                    }
                }
            }
        }
        if n >= min_count {
            let score = if values.is_some() { sum / n as f64 } else { 1.0 };
            out.push(Box2 { x: l, y: t, w: r - l + 1, h: b - t + 1, count: n, score });
        }
    }
    out
}

pub fn text_boxes(prob: &[f32], w: usize, h: usize, threshold: f64, min_score: f64) -> Vec<Box2> {
    let mask: Vec<u8> = prob.iter().map(|p| (*p as f64 > threshold) as u8).collect();
    components(&mask, w, h, 6, Some(prob))
        .into_iter()
        .filter(|c| c.score >= min_score && c.w >= 3 && c.h >= 3)
        .map(|c| {
            let grow = ((c.w * c.h) as f64 * 1.5 / (2 * (c.w + c.h)) as f64).round() as usize;
            let (x, y) = (c.x.saturating_sub(grow), c.y.saturating_sub(grow));
            Box2 {
                x,
                y,
                w: w.min(c.x + c.w + grow) - x,
                h: h.min(c.y + c.h + grow) - y,
                ..c
            }
        })
        .collect()
}

pub struct Tensor {
    pub x: usize,
    pub y: usize,
    pub w: usize,
    pub h: usize,
    pub out_w: usize,
    pub out_h: usize,
    pub mean: [f64; 3],
    pub std: [f64; 3],
}

/// CHW em BGR.
pub fn tensor(d: &[u8], width: usize, t: &Tensor) -> Vec<f32> {
    let mut crop = Vec::with_capacity(t.w * t.h * 4);
    for y in t.y..t.y + t.h {
        crop.extend_from_slice(&d[(y * width + t.x) * 4..][..t.w * 4]);
    }
    let r = resize(&crop, t.w, t.h, t.out_w, t.out_h);
    let mut out = Vec::with_capacity(t.out_w * t.out_h * 3);
    for c in 0..3 {
        // Só há 256 valores possíveis por canal.
        let table: Vec<f32> =
            (0..256).map(|v| ((v as f64 / 255.0 - t.mean[c]) / t.std[c]) as f32).collect();
        out.extend(r.chunks_exact(4).map(|p| table[p[2 - c] as usize]));
    }
    out
}

pub fn flatten(d: &[u8], background: u32) -> Vec<u8> {
    let bg = [(background >> 16) as u8, (background >> 8) as u8, background as u8];
    let mut out = Vec::with_capacity(d.len() / 4 * 3);
    for p in d.chunks_exact(4) {
        if p[3] == 255 {
            out.extend_from_slice(&p[..3]);
        } else {
            let a = p[3] as u32;
            for k in 0..3 {
                out.push(((p[k] as u32 * a + bg[k] as u32 * (255 - a) + 127) / 255) as u8);
            }
        }
    }
    out
}

fn paeth(a: u8, b: u8, c: u8) -> u8 {
    let (ia, ib, ic) = (a as i16, b as i16, c as i16);
    let p = ia + ib - ic;
    let (pa, pb, pc) = ((p - ia).abs(), (p - ib).abs(), (p - ic).abs());
    if pa <= pb && pa <= pc {
        a
    } else if pb <= pc {
        b
    } else {
        c
    }
}

/// Aplica a cada linha o filtro de menor custo estimado.
fn filter_rows(rgb: &[u8], w: usize) -> Vec<u8> {
    let stride = w * 3;
    let mut out = Vec::with_capacity(rgb.len() + rgb.len() / stride);
    let zero = vec![0u8; stride];
    let mut trial = [zero.clone(), zero.clone(), zero.clone(), zero.clone()];
    let mut up: &[u8] = &zero;
    for row in rgb.chunks_exact(stride) {
        trial[0].copy_from_slice(row);
        for i in 0..stride {
            let (a, c) = if i >= 3 { (row[i - 3], up[i - 3]) } else { (0, 0) };
            trial[1][i] = row[i].wrapping_sub(a);
            trial[2][i] = row[i].wrapping_sub(up[i]);
            trial[3][i] = row[i].wrapping_sub(paeth(a, up[i], c));
        }
        let cost =
            |t: &Vec<u8>| t.iter().map(|&v| if v < 128 { v as u32 } else { 256 - v as u32 }).sum::<u32>();
        let best = (0..4).min_by_key(|&k| cost(&trial[k])).unwrap();
        out.push(if best == 3 { 4 } else { best as u8 });
        out.extend_from_slice(&trial[best]);
        up = row;
    }
    out
}

pub fn png(d: &[u8], w: usize, h: usize, background: u32, level: u32) -> Option<Vec<u8>> {
    let raw = filter_rows(&flatten(d, background), w);
    let mut z = flate2::write::ZlibEncoder::new(Vec::new(), flate2::Compression::new(level));
    z.write_all(&raw).ok()?;
    let data = z.finish().ok()?;

    let mut out = b"\x89PNG\r\n\x1a\n".to_vec();
    let mut chunk = |kind: &[u8; 4], body: &[u8]| {
        out.extend((body.len() as u32).to_be_bytes());
        out.extend(kind);
        out.extend(body);
        let mut crc = flate2::Crc::new();
        crc.update(kind);
        crc.update(body);
        out.extend(crc.sum().to_be_bytes());
    };
    let mut header = Vec::with_capacity(13);
    header.extend((w as u32).to_be_bytes());
    header.extend((h as u32).to_be_bytes());
    header.extend([8, 2, 0, 0, 0]); // 8 bits, color type 2 (RGB)
    chunk(b"IHDR", &header);
    chunk(b"sRGB", &[0]);
    chunk(b"IDAT", &data);
    chunk(b"IEND", &[]);
    Some(out)
}

pub fn jpeg(d: &[u8], w: usize, h: usize, background: u32, quality: u8) -> Option<Vec<u8>> {
    let rgb = flatten(d, background);
    let mut out = Vec::new();
    let mut encoder = jpeg_encoder::Encoder::new(&mut out, quality);
    // Sem subamostragem de cor, para o texto não borrar.
    encoder.set_sampling_factor(jpeg_encoder::SamplingFactor::F_1_1);
    encoder
        .encode(&rgb, w.try_into().ok()?, h.try_into().ok()?, jpeg_encoder::ColorType::Rgb)
        .ok()?;
    Some(out)
}
