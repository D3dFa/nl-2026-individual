open System
open System.Threading

let isPrime n =
    n >= 2 &&
    (let limit = int (sqrt (float n))
     seq { 2 .. limit } |> Seq.forall (fun d -> n % d <> 0))

let workers = 4
let upper = 1000
let counts = Array.zeroCreate<int> workers
let threads =
    Array.init workers (fun i ->
        Thread(ThreadStart(fun () ->
            let first = i * upper / workers + 1
            let last = (i + 1) * upper / workers
            counts.[i] <- seq { first .. last } |> Seq.filter isPrime |> Seq.length)))

threads |> Array.iter (fun t -> t.Start())
threads |> Array.iter (fun t -> t.Join())
let total = Array.sum counts
assert (total = 168)
printfn "workers: %d" workers
printfn "primes: %d" total
