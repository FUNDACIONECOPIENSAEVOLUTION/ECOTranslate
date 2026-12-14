pub fn rms(samples: &[f32]) -> f32 {
    if samples.is_empty() {
        return 0.0;
    }
    let energy: f64 = samples.iter().map(|x| f64::from(*x) * f64::from(*x)).sum();
    (energy / samples.len() as f64).sqrt() as f32
}

pub fn is_silent(samples: &[f32], threshold: f32) -> bool {
    rms(samples) < threshold
}

pub fn peak(samples: &[f32]) -> f32 {
    samples.iter().map(|x| x.abs()).fold(0.0_f32, f32::max)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn silence_detected() {
        assert!(is_silent(&[0.0; 480], 0.01));
    }

    #[test]
    fn signal_detected() {
        assert!(!is_silent(&[0.5; 480], 0.01));
    }

    #[test]
    fn peak_correct() {
        assert_eq!(peak(&[-0.8, 0.3, 0.1]), 0.8);
    }

    #[test]
    fn empty_audio() {
        assert_eq!(rms(&[]), 0.0);
    }
}

