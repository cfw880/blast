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


-export([is_connected/0, insert/2, read/1]).

-export([insert_deployment/2, read_deployment/1, insert_containers/2, read_containers/1]).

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

handle_call({insert, K, V}, _From, St) ->
	{reply, eredis:q(St, ["SET", K, V]), St};

handle_call({read, K}, _From, St) ->
	{reply, eredis:q(St, ["GET", K]), St};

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


insert(K, V) when is_list(V);is_map(V) ->
	V2 = binary_to_list(base64:encode(term_to_binary(V))),
	gen_server:call(?MODULE, {insert, K, V2}).

read(K) ->
	case gen_server:call(?MODULE, {read, K}) of
		{ok, undefined} -> {error, notfound};
		{ok, V} ->	{ok, binary_to_term(base64:decode(V))}
	end.

insert_deployment(K, V) -> insert(K ++ ":deployment", V).

insert_containers(K, V) -> insert(K ++ ":containers", V).

read_deployment(K) ->	read(K ++ ":deployment").

read_containers(K) -> read(K ++ ":containers").

