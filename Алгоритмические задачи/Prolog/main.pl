edge(a, b).
edge(b, c).
edge(c, a).
edge(c, d).
edge(b, e).

path(Start, Goal, Path) :-
    visit(Start, Goal, [Start], Reverse),
    reverse(Reverse, Path).

visit(Goal, Goal, Seen, Seen).
visit(Node, Goal, Seen, Path) :-
    edge(Node, Next),
    \+ member(Next, Seen),
    visit(Next, Goal, [Next|Seen], Path).

main :-
    once(path(a, d, Path)),
    Path = [a,b,c,d],
    \+ path(a, z, _),
    atomic_list_concat(Path, ' -> ', Output),
    writeln(Output),
    halt(0).
main :- halt(1).

:- initialization(main, main).
