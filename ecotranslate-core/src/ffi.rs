#[unsafe(no_mangle)]
pub extern "C" fn eco_abi_version() -> u32 {
    1
}

#[unsafe(no_mangle)]
pub extern "C" fn eco_cpu_avx2() -> u32 {
    if cfg!(any(target_arch = "x86", target_arch = "x86_64")) {
        #[cfg(any(target_arch = "x86", target_arch = "x86_64"))]
        {
            return u32::from(std::is_x86_feature_detected!("avx2"));
        }
    }
    0
}

#[unsafe(no_mangle)]
pub extern "C" fn eco_cpu_fma() -> u32 {
    #[cfg(any(target_arch = "x86", target_arch = "x86_64"))]
    {
        return u32::from(std::is_x86_feature_detected!("fma"));
    }
    #[cfg(not(any(target_arch = "x86", target_arch = "x86_64")))]
    {
        0
    }
}

#[unsafe(no_mangle)]
pub extern "C" fn eco_available_threads() -> u32 {
    std::thread::available_parallelism()
        .map(|n| n.get() as u32)
        .unwrap_or(1)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn abi_version_valid() {
        assert_eq!(eco_abi_version(), 1);
    }

    #[test]
    fn threads_available() {
        assert!(eco_available_threads() >= 1);
    }

    #[test]
    fn feature_flags_are_bool() {
        assert!(eco_cpu_avx2() <= 1 && eco_cpu_fma() <= 1);
    }
}

