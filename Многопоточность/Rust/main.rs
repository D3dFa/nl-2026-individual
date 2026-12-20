use std::thread;

const N: u64 = 1_000_000;
const WORKERS: u64 = 4;

fn main() {
    let jobs: Vec<_> = (0..WORKERS).map(|i| {
        let start = i * N / WORKERS + 1;
        let end = (i + 1) * N / WORKERS;
        thread::spawn(move || (start..=end).sum::<u64>())
    }).collect();
    let total: u64 = jobs.into_iter()
        .map(|job| job.join().expect("worker panicked")).sum();
    assert_eq!(total, N * (N + 1) / 2);
    println!("workers: {}", WORKERS);
    println!("sum: {}", total);
}
