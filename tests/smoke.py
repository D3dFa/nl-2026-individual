#!/usr/bin/env python3
"""Compile/run the 20 programs and compare their results with the fixtures.

No third-party Python modules are needed. Network tests use localhost only.
"""
import argparse
import os
from pathlib import Path
import queue
import shutil
import subprocess
import sys
import tempfile
import threading

ROOT = Path(__file__).resolve().parents[1]
TIMEOUT = 180
WORKS = {name: ROOT / path for name, path in {'01-rust': 'Многопоточность/Rust', '02-kotlin': 'Многопоточность/Kotlin', '03-fsharp': 'Многопоточность/F#', '04-d': 'Многопоточность/D', '05-haskell': 'Алгоритмические задачи/Haskell', '06-ocaml': 'Алгоритмические задачи/OCaml', '07-prolog': 'Алгоритмические задачи/Prolog', '08-scheme': 'Алгоритмические задачи/Scheme', '09-ruby': 'Ввод-вывод/Ruby', '10-perl': 'Ввод-вывод/Perl', '11-lua': 'Ввод-вывод/Lua', '12-nim': 'Ввод-вывод/Nim', '13-elixir': 'Клиент-серверное взаимодействие/Elixir', '14-erlang': 'Клиент-серверное взаимодействие/Erlang', '15-groovy': 'Клиент-серверное взаимодействие/Groovy', '16-scala': 'Клиент-серверное взаимодействие/Scala', '17-clojure': 'Конвертация данных/Clojure', '18-ada': 'Конвертация данных/Ada', '19-common-lisp': 'Конвертация данных/Common Lisp', '20-standard-ml': 'Конвертация данных/Standard ML'}.items()}
ENV = dict(os.environ, DOTNET_NOLOGO="1", DOTNET_CLI_TELEMETRY_OPTOUT="1", DOTNET_ADD_GLOBAL_TOOLS_TO_PATH="0", DOTNET_SKIP_FIRST_TIME_EXPERIENCE="1")


class MissingTool(Exception):
    pass


def executable(name):
    result = shutil.which(name)
    if not result and name == "perl" and os.name == "nt":
        fallback = Path(os.environ.get("ProgramFiles", r"C:\Program Files")) / "Git/usr/bin/perl.exe"
        if fallback.is_file():
            result = str(fallback)
    if not result:
        raise MissingTool(name)
    return result


def run(command, cwd, stdin=None):
    command = [executable(command[0]), *map(str, command[1:])]
    result = subprocess.run(command, cwd=cwd, input=stdin, env=ENV,
                            text=True, encoding="utf-8", errors="replace",
                            capture_output=True, timeout=TIMEOUT)
    if result.returncode:
        raise RuntimeError(f"{command} exited {result.returncode}\n{result.stdout}\n{result.stderr}")
    return result.stdout


def network(command, cwd, message=None):
    command = [executable(command[0]), *map(str, command[1:])]
    process = subprocess.Popen(command + ["server", "0"], cwd=cwd, env=ENV,
                               stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                               text=True, encoding="utf-8", errors="replace")
    messages = queue.Queue()

    def relay():
        for line in process.stdout:
            messages.put(line.rstrip())
        messages.put(None)

    reader = threading.Thread(target=relay, daemon=True)
    reader.start()
    logs = []
    try:
        while True:
            line = messages.get(timeout=60)
            if line is None:
                raise RuntimeError("Server exited before READY: " + "\n".join(logs))
            logs.append(line)
            if line.startswith("READY "):
                port = str(int(line.split()[1]))
                break
        args = command + ["client", port]
        if message is not None:
            args.append(message)
        actual = run(args, cwd)
        code = process.wait(timeout=15)
        if code:
            raise RuntimeError(f"Server exited {code}")
        return actual
    finally:
        if process.poll() is None:
            process.kill()
        process.wait(timeout=10)
        reader.join(timeout=2)
        if process.stdout is not None:
            process.stdout.close()


def verify(name, source, tmp):
    src = source
    test = source
    outfile = tmp / "result.txt"
    binary = tmp / ("program.exe" if os.name == "nt" else "program")

    if name == "01-rust":
        run(["rustc", "--edition=2021", src / "main.rs", "-o", binary], tmp)
        return run([str(binary)], tmp)
    if name == "02-kotlin":
        jar = tmp / "counter.jar"
        run(["kotlinc", src / "Main.kt", "-include-runtime", "-d", jar], tmp)
        return run(["java", "-jar", jar], tmp)
    if name == "03-fsharp":
        return run(["dotnet", "fsi", "--nologo", src / "main.fsx"], tmp)
    if name == "04-d":
        run(["ldc2", src / "main.d", "-of=" + str(binary)], tmp)
        return run([str(binary)], tmp)
    if name == "05-haskell":
        return run(["runghc", src / "Main.hs"], tmp)
    if name == "06-ocaml":
        return run(["ocaml", src / "main.ml"], tmp)
    if name == "07-prolog":
        return run(["swipl", "-q", "-s", src / "main.pl"], tmp)
    if name == "08-scheme":
        return run(["guile", "--no-auto-compile", "-s", src / "main.scm"], tmp)
    if name == "09-ruby":
        run(["ruby", src / "main.rb", test / "input.txt", outfile], tmp)
    elif name == "10-perl":
        return run(["perl", src / "main.pl"], tmp, (test / "input.txt").read_text())
    elif name == "11-lua":
        run(["lua5.4", src / "main.lua", test / "input.log", outfile], tmp)
    elif name == "12-nim":
        run(["nim", "c", "--hints:off", "--nimcache:" + str(tmp / "cache"),
             "-o:" + str(binary), src / "main.nim"], tmp)
        return run([str(binary), test / "input.txt"], tmp)
    elif name == "13-elixir":
        return network(["elixir", src / "main.exs"], tmp, "hello")
    elif name == "14-erlang":
        return network(["escript", src / "main.escript"], tmp, "network")
    elif name == "15-groovy":
        return network(["groovy", src / "main.groovy"], tmp, "17 25")
    elif name == "16-scala":
        run(["scalac", "-d", tmp, src / "Main.scala"], tmp)
        return network(["scala", "-nc", "-cp", tmp, "Main"], tmp)
    elif name == "17-clojure":
        run(["clojure", src / "main.clj", test / "input.tsv", outfile], tmp)
    elif name == "18-ada":
        run(["gnatmake", "-q", src / "main.adb", "-o", binary], tmp)
        run([str(binary), test / "input.tsv", outfile], tmp)
    elif name == "19-common-lisp":
        run(["sbcl", "--script", src / "main.lisp", test / "input.properties", outfile], tmp)
    elif name == "20-standard-ml":
        shutil.copyfile(test / "sample.txt", tmp / "input.txt")
        run(["sml", src / "main.sml"], tmp, "")
        outfile = tmp / "output.xml"
    else:
        raise ValueError(f"Unknown work: {name}")
    return outfile.read_text(encoding="utf-8")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--only", nargs="+", choices=sorted(WORKS), help="select one or more works")
    parser.add_argument("--skip-missing", action="store_true", help="skip unavailable toolchains")
    args = parser.parse_args()
    selected = args.only or sorted(WORKS)
    passed = failed = skipped = 0
    for name in selected:
        folder = WORKS[name]
        try:
            expected = (folder / "expected.txt").read_text(encoding="utf-8")
            with tempfile.TemporaryDirectory(prefix=name + "-") as tmp:
                actual = verify(name, folder, Path(tmp))
            if actual != expected:
                raise AssertionError(f"Expected {expected!r}, got {actual!r}")
        except MissingTool as error:
            if args.skip_missing:
                print(f"SKIP {name}: missing {error}", flush=True)
                skipped += 1
                continue
            print(f"FAIL {name}: missing {error}", flush=True)
            failed += 1
        except Exception as error:
            print(f"FAIL {name}: {error}", flush=True)
            failed += 1
        else:
            print(f"PASS {name}", flush=True)
            passed += 1
    print(f"RESULT: {passed} passed, {failed} failed, {skipped} skipped")
    return int(failed != 0)


if __name__ == "__main__":
    sys.exit(main())
