-module(vehicle).

-export([start/2]).

start(Origin, Transit) ->
    io:format("New vehicle ~p coming from ~p, transiting ~p~n", [self(), Origin, Transit]),
    intersection ! {request_cross, {self(), Origin, Transit}},
    receive proceed -> io:format("~p proceeding~n", [self()]) end.
