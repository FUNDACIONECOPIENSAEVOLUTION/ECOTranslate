use std::time::Instant;

pub struct Latency {
    start: Instant,
}

impl Latency {
    pub fn start() -> Self {
        Self { start: Instant::now() }
    }

    pub fn elapsed_ms(&self) -> f64 {
        self.start.elapsed().as_secs_f64() * 1000.0
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn timer_works() {
        let timer = Latency::start();
        std::thread::sleep(std::time::Duration::from_millis(20));
        assert!(timer.elapsed_ms() >= 20.0);
    }
}

