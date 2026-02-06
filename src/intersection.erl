-module(intersection).

-export([start_link/0]).

start_link() -> {ok, spawn_link(fun() -> start() end)}.

start() ->
    register(intersection, self()),
    % erlang:send_after(rand:uniform(15000) + 10000, self(), crash),
    erlang:send_after(5000, self(), light_change),
    loop([], north_south_straight).

loop(VehicleQueue, CurrentState) ->
    {CanProceed, NewQueue} = lists:partition(
        fun({_, Origin, Transit}) -> can_proceed(CurrentState, {Origin, Transit}) end,
        VehicleQueue
    ),
    lists:foreach(
        fun(X) -> X ! proceed end,
        lists:map(
            fun({Pid, _, _}) -> Pid end,
            lists:reverse(CanProceed)
        )
    ),
    receive
        light_change ->
            erlang:send_after(5000, self(), light_change),
            NewState = next_state(CurrentState),
            io:format("New state: ~p~n", [NewState]),
            loop(NewQueue, NewState);
        {request_cross, Vehicle} ->
            loop([Vehicle | NewQueue], CurrentState);
        crash ->
            io:format("Simulated malfunction~n"),
            exit(simulated_malfunction)
    end.

next_state(north_south_straight) -> east_west_left;
next_state(east_west_left) -> east_west_straight;
next_state(east_west_straight) -> north_south_left;
next_state(north_south_left) -> north_south_straight.

can_proceed(_, {_, right}) -> true;
can_proceed(north_south_left, {Origin, left}) when Origin == north; Origin == south -> true;
can_proceed(north_south_straight, {Origin, straight}) when Origin == north; Origin == south -> true;
can_proceed(east_west_left, {Origin, left}) when Origin == east; Origin == west -> true;
can_proceed(east_west_straight, {Origin, straight}) when Origin == east; Origin == west -> true;
can_proceed(_, {_, _}) -> false.
