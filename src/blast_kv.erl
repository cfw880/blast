-module(blast_kv).
-behaviour(gen_server).

%% API.
-export([start_link/0, start_link/1]).

%% gen_server.
-export([init/1]).
-export([handle_call/3]).
-export([handle_cast/2]).
-export([handle_info/2]).
-export([terminate/2]).
-export([code_change/3]).


-export([is_connected/0]).

%% API.

-spec start_link() -> {ok, pid()}.
start_link() ->
	C = application:get_env(blast, redis),
	start_link(C).

start_link(C) ->
		gen_server:start_link({local, ?MODULE}, ?MODULE, C, []).
	

%% gen_server.

init(C) ->
	{ok, P} = eredis:start_link(C, 1),
	{ok, P}.

handle_call(ping, _From, St) ->
	{reply, eredis:q(St, ["PING"]), St};

handle_call(_Request, _From, State) ->
	{reply, ignored, State}.

handle_cast(_Msg, State) ->
	{noreply, State}.

handle_info(_Info, State) ->
	{noreply, State}.

terminate(_Reason, _State) ->
	ok.

code_change(_OldVsn, State, _Extra) ->
	{ok, State}.


is_connected() ->
	case gen_server:call(?MODULE, ping) of
		{ok, <<"PONG">>} -> true;
		{error, no_connection} -> false
	end.



