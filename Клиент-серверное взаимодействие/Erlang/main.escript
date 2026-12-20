#!/usr/bin/env escript
-mode(compile).

main(["server", PortStr]) ->
    Port = list_to_integer(PortStr),
    {ok, Socket} = gen_udp:open(Port, [binary, {active, false}, {ip, {127,0,0,1}}]),
    try
        {ok, {_Ip, Actual}} = inet:sockname(Socket),
        io:format("READY ~B~n", [Actual]),
        {ok, {From, FromPort, Data}} = gen_udp:recv(Socket, 0, 30000),
        Reply = integer_to_binary(byte_size(Data)),
        ok = gen_udp:send(Socket, From, FromPort, Reply)
    after
        gen_udp:close(Socket)
    end;
main(["client", PortStr, Message]) ->
    Port = list_to_integer(PortStr),
    {ok, Socket} = gen_udp:open(0, [binary, {active, false}, {ip, {127,0,0,1}}]),
    try
        ok = gen_udp:send(Socket, {127,0,0,1}, Port, list_to_binary(Message)),
        {ok, {{127,0,0,1}, Port, Reply}} = gen_udp:recv(Socket, 0, 5000),
        io:format("~s~n", [Reply])
    after
        gen_udp:close(Socket)
    end;
main(_) ->
    io:format(standard_error, "Usage: server PORT | client PORT MESSAGE~n", []),
    halt(1).
