FROM mcr.microsoft.com/dotnet/sdk:8.0-bookworm-slim

# Only compiler/interpreter packages are installed. Programs use standard libraries.
ENV DEBIAN_FRONTEND=noninteractive \
    DOTNET_NOLOGO=1 \
    DOTNET_CLI_TELEMETRY_OPTOUT=1 \
    JAVA_HOME=/usr/lib/jvm/default-java
RUN apt-get update && apt-get install -y --no-install-recommends \
    python3 build-essential default-jdk rustc kotlin ldc ghc ocaml swi-prolog-nox \
    guile-3.0 ruby perl lua5.4 nim elixir erlang-base groovy scala clojure gnat sbcl smlnj \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /assignment
COPY . .
CMD ["python3", "tests/smoke.py"]
