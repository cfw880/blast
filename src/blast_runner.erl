-module(blast_runner).
-export([validate/1, run/1, play/1]).

-define(URL, "https://source-cont.integrati.cloud/api/v4/projects/{PROJECTID}/repository/files/{DEPLOYFILE}/raw?ref={REF}").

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



-spec run({ok, map()}) -> {ok, term()} | {error, term()};
    ({error, atom(), #{}}) -> ok.

run({ok, D}) ->
    Hash = blast_tools:hash(D),
    case maps:get(state, D) of
        "enable" ->
            case was_exec(Hash) of
                true -> {error, task_already_exec, blast_tools:censor(D)};
                false ->
                    %spawn(blast_runner, play, [D])
                    play(D)
            end;
        "disable" ->
            disabling(Hash)
    end;

run({error, E, D}) -> 
    {error, E, D}.
    
play(D) ->
    _Token      = maps:get(token, D),
    ProjectId  = blast_tools:to_str(maps:get(projectid, D)),
    DeployFile = uri_string:quote(maps:get(deployfile, D)),
    Ref        = maps:get(ref, D),
    _Tier       = blast_tools:which_tier(Ref),

    _Url = blast_http:make_url(?URL, [{"{PROJECTID}", ProjectId}, {"{DEPLOYFILE}", DeployFile},
         {"{REF}", Ref}]),
    
    %Resp = blast_tools:download_file([{"PRIVATE-TOKEN", Token}], Url),

    %io:format("playing ~p~n", [Resp]).
    ok.


was_exec(_) -> false.


disabling(Hash) ->
    % search in redis for deployment name to delete
    ok.
