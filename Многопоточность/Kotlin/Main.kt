import java.util.concurrent.atomic.AtomicInteger

fun main() {
    val counter = AtomicInteger(0)
    val workers = List(5) {
        Thread {
            repeat(10_000) { counter.incrementAndGet() }
        }
    }
    workers.forEach { it.start() }
    workers.forEach { it.join() }
    check(counter.get() == 50_000)
    println("workers: ${workers.size}")
    println("counter: ${counter.get()}")
}
