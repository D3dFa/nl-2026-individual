defmodule UppercaseService do
  @ip {127, 0, 0, 1}
  @opts [:binary, packet: :line, active: false]

  def server(port) do
    {:ok, listener} = :gen_tcp.listen(port, @opts ++ [ip: @ip, reuseaddr: true])
    {:ok, actual_port} = :inet.port(listener)
    IO.puts("READY #{actual_port}")
    try do
      {:ok, socket} = :gen_tcp.accept(listener, 30_000)
      try do
        {:ok, line} = :gen_tcp.recv(socket, 0, 5_000)
        :ok = :gen_tcp.send(socket, String.upcase(line))
      after
        :gen_tcp.close(socket)
      end
    after
      :gen_tcp.close(listener)
    end
  end

  def client(port, message) do
    {:ok, socket} = :gen_tcp.connect(@ip, port, @opts, 5_000)
    try do
      :ok = :gen_tcp.send(socket, message <> "\n")
      {:ok, reply} = :gen_tcp.recv(socket, 0, 5_000)
      IO.write(reply)
    after
      :gen_tcp.close(socket)
    end
  end
end

case System.argv() do
  ["server", port] -> UppercaseService.server(String.to_integer(port))
  ["client", port, msg] -> UppercaseService.client(String.to_integer(port), msg)
  _ -> IO.puts(:stderr, "Usage: main.exs server PORT | client PORT MESSAGE")
       System.halt(1)
end
