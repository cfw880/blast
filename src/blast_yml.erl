-module(blast_yml).


-type kindtype() :: string().
-type kindlist() :: [tuple()].

-export([
	validate_kube/1,
	read_file/1,
	read_stream/1,
	locate_kind/2,
	search/2,
	locate/2,
	list_containers/1,
	list_containers_image/1
	 ]).


validate_kube(F) ->
	%% kubeconform exige que o arquivo kube tenha extensao .yml
	TempFile = string:chomp(os:cmd("mktemp"))++".yml",
	ok = file:write_file(TempFile, F),
	case os:cmd(code:priv_dir(blast) ++ "/kubeconform " ++ TempFile) of
		R when erlang:length(R) > 0 -> invalid;
		R when erlang:length(R) == 0 -> valid
	end.
		
			
	


read_stream(S) ->
	application:start(yamerl),
	try 
		{ok, yamerl_constr:string(S)}
	catch throw:_ ->
		{error, yaml_format_invalid}
	end.


read_file(File) ->
	application:start(yamerl),
	try 
		{ok, yamerl_constr:file(File)}
	catch throw:_ ->
		{error, yaml_format_invalid}
	end.

-spec locate_kind(kindtype(), list()) -> {ok, kindlist()} | {error, atom()}.
locate_kind(Kind, List) ->
	Fun = fun(X,Acc) -> 
		case lists:keysearch("kind",1,X) of
		{value, {"kind", Kind}} -> Acc ++ [X] ;
		{value, _} -> Acc;
		false -> Acc
		end
	end,
	case lists:foldr(Fun, [], List) of
		[] -> {error, {Kind, notfound}};
		L -> {ok, L}
	end.


locate(K, AllElements) ->
	locate(K, AllElements, []).

locate(K, [H|T], Acc) ->
	Acc2 = Acc ++ search(K, H),
	locate(K, T, Acc2);

locate(_, [], Acc) -> Acc.
	

search([H|T], List) ->
	search(T, get_value(H, List));

search(_, undefined) -> notfound;

search([], List) -> List.

list_containers(List) ->
	search(["spec","template","spec","containers"], List).

list_containers_image(List) ->
	[{search(["name"], X), search(["image"], X)} || X <- List].
	
get_value(_,[]) -> undefined;
get_value(_, undefined) -> undefined;
get_value(K, L) ->
	proplists:get_value(K,L, undefined).


