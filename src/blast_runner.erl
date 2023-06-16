-module(blast_runner).
-export([validate/1, hash/1, run/1, play/1, make_url/2]).

validate(#{group := undefined} = M) -> {error, group_notfound, M};

validate(#{projectid := 0} = M) -> {error, projectid_notfound, M};

validate(#{deployfile := undefined} = M) -> {error, deployfile_notfound, M};

validate(#{application := undefined} = M) -> {error, application_notfound, M};

validate(#{group := Group} = M) ->
    case ets:lookup(token, Group) of
        [] -> {error, group_token_notfound, M};
        [{Group, Token}] -> {ok, maps:put(token, Token, M)}
    end;

validate(Data) -> {ok, Data}.



-spec hash(map()) -> string().
hash(D) -> base64:encode(crypto:hash(md5, term_to_binary(D))).

-spec run(map()) -> {ok, term()} | {error, term()}.
run(D) ->
    spawn(blast_runner, play, [D]).

play({ok, D}) ->
    Hash = hash(D),
    Token      = maps:get(token, D),
    ProjectId  = integer_to_list(maps:get(projectid, D)),
    DeployFile = maps:get(deployfile, D),
    Ref        = maps:get(ref, D),

    [{source_url, Url}] = ets:lookup(config, source_url),
    Url2 = make_url(Url, [{"{PROJECTID}", ProjectId}, {"{DEPLOYFILE}", DeployFile},
        {"{REF}", Ref}]),
    
    Resp = download_file([{"PRIVATE-TOKEN", Token}], Url2),

    io:format("playing ~p~n", [Resp]);

play({error, E, D}) -> 
    io:format("fail ~p ~p~n", [E, D]).


make_url(Template, [{K,V} | T]) ->
    make_url(
        re:replace(Template, K, V, [{return, list}])
    , T);
make_url(T, []) -> T.

download_file(Header, Url) ->
    case httpc:request(get, {Url, Header}, [{ssl, [{verify, verify_none}]}], []) of
        {ok, {{_, 200, _}, _, Body}} -> {ok, Body};
        {ok, {{_, Err, _}, _, _}} -> {error, {Url, Err}};
        {error, Err} -> {error, Err}
    end.