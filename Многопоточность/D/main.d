import core.thread : Thread;
import std.algorithm : max;
import std.stdio : writeln;

void main() {
    immutable int[] values = [-4, 17, 3, 21, -8, 41, 5, 12, 0];
    enum workers = 3;
    int[workers] partial;
    Thread[workers] threads;

    Thread makeWorker(size_t id) {
        return new Thread({
            size_t start = id * values.length / workers;
            size_t end = (id + 1) * values.length / workers;
            int best = values[start];
            foreach (v; values[start .. end]) best = max(best, v);
            partial[id] = best;
        });
    }
    foreach (i; 0 .. workers) {
        threads[i] = makeWorker(i);
        threads[i].start();
    }
    foreach (t; threads) t.join();
    int result = partial[0];
    foreach (v; partial[]) result = max(result, v);
    assert(result == 41);
    writeln("workers: ", workers);
    writeln("maximum: ", result);
}
