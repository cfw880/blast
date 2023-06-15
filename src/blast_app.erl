-module(blast_app).
-behaviour(application).

-export([start/2]).
-export([stop/1]).

start(_Type, _Args) ->
	start_http(),
	blast_sup:start_link().

stop(_State) ->
	cowboy:stop_listener(http).


start_http() ->
	Dispatch = cowboy_router:compile([
		{'_', [
			{"/", cowboy_static, {priv_file, blast, "index.html"}},
			{"/upload", upload_h, []},
			{"/hooks", hook_h, []}
		]}
	]),
	{ok, _} = cowboy:start_clear(http, [{port, 8080}], #{
		env => #{dispatch => Dispatch}
	}).