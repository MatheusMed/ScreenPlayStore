//! OKLab, com as mesmas constantes de `lib/core/color_math.dart`.

#[derive(Clone, Copy)]
pub struct Lab {
    pub l: f64,
    pub a: f64,
    pub b: f64,
}

fn to_linear(c: f64) -> f64 {
    if c <= 0.04045 { c / 12.92 } else { ((c + 0.055) / 1.055).powf(2.4) }
}

fn to_srgb(c: f64) -> f64 {
    if c <= 0.0031308 { c * 12.92 } else { 1.055 * c.powf(1.0 / 2.4) - 0.055 }
}

impl Lab {
    pub fn from_rgb(r: f64, g: f64, b: f64) -> Lab {
        let (r, g, b) = (to_linear(r / 255.0), to_linear(g / 255.0), to_linear(b / 255.0));
        let l = (0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b).cbrt();
        let m = (0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b).cbrt();
        let s = (0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b).cbrt();
        Lab {
            l: 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
            a: 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
            b: 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s,
        }
    }

    pub fn distance(self, o: Lab) -> f64 {
        let (l, a, b) = (self.l - o.l, self.a - o.a, self.b - o.b);
        (l * l + a * a + b * b).sqrt()
    }

    fn linear(self) -> [f64; 3] {
        let l = (self.l + 0.3963377774 * self.a + 0.2158037573 * self.b).powi(3);
        let m = (self.l - 0.1055613458 * self.a - 0.0638541728 * self.b).powi(3);
        let s = (self.l - 0.0894841775 * self.a - 1.2914855480 * self.b).powi(3);
        [
            4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
            -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
            -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s,
        ]
    }

    /// Reduz o croma até a cor caber em sRGB.
    pub fn to_argb(self) -> u32 {
        let mut c = self;
        for _ in 0..24 {
            if c.linear().iter().all(|v| (-1e-4..=1.0 + 1e-4).contains(v)) {
                break;
            }
            c = Lab { l: c.l.clamp(0.0, 1.0), a: c.a * 0.9, b: c.b * 0.9 };
        }
        c.linear().iter().fold(0xff, |acc, v| {
            let ch = (to_srgb(v.clamp(0.0, 1.0)) * 255.0).round().clamp(0.0, 255.0);
            acc << 8 | ch as u32
        })
    }
}
