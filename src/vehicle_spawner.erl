-module(vehicle_spawner).

-export([start_link/0]).

start_link() ->
    {ok, spawn_link(fun() -> loop() end)}.

loop() ->
    erlang:send_after(rand:uniform(2000), self(), spawn_new),
    receive spawn_new -> spawn(fun() -> vehicle:start(random_origin(), random_transit()) end) end,
    loop().

random_origin() -> random_origin(rand:uniform(4)).
random_origin(1) -> east;
random_origin(2) -> north;
random_origin(3) -> west;
random_origin(4) -> south.

random_transit() -> random_transit(rand:uniform(3)).
random_transit(1) -> left;
random_transit(2) -> straight;
random_transit(3) -> right.
