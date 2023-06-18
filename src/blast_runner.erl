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
                    play(D)
            end;
        "disable" ->
            disabling(Hash)
    end;

run({error, E, D}) -> 
    {error, E, D}.
    
play(D) ->
    Token      = maps:get(token, D),
    ProjectId  = blast_tools:to_str(maps:get(projectid, D)),
    DeployFile = uri_string:quote(maps:get(deployfile, D)),
    Ref        = maps:get(ref, D),
    Tier       = blast_tools:which_tier(Ref),

    Url = blast_http:make_url(?URL, [{"{PROJECTID}", ProjectId}, {"{DEPLOYFILE}", DeployFile},
         {"{REF}", Ref}]),
    
    case blast_tools:download_file([{"PRIVATE-TOKEN", Token}], Url) of
        {error, {Url, 404}} -> {error, deployfile_notfound_in_project, blast_tools:censor(D)};
        {error, {Url, 401}} -> {error, token_not_valid_401, blast_tools:censor(D)};
        {error, {Url, 403}} -> {error, token_not_valid_403, blast_tools:censor(D)};
        {ok, Content} -> 
            case blast_yml:read_stream(Content) of
                {ok, Yml} ->
                    {ok, DeploymentSpec} = blast_yml:locate_kind("Deployment", Yml),
                    Deployment         = blast_yml:locate(["metadata"], DeploymentSpec),
                    ContainerList  = blast_yml:locate(["spec","template","spec","containers"],DeploymentSpec),
                    blast_kv:insert_deployment(blast_tools:hash(D), Deployment),
                    blast_kv:insert(blast_tools:hash(D)++":containers", ContainerList),
                    io:format("playing in tier: ~p  ~p~n~p", [Tier, Deployment, ContainerList]),
                    {ok, task_exec, blast_tools:hash(D)};
                {error, E} -> {error, E, blast_tools:censor(D)}
            end
    end.
    


was_exec(Hash) -> 
    case blast_kv:read_deployment(Hash) of
        {error, notfound} -> false;
        {ok, _} -> true
    end.

disabling(Hash) ->
    % search in redis for deployment name to delete
    case blast_kv:read(Hash ++ ":disabled") of
        {error, notfound} -> 
            {ok, Meta} = base_kv:read_deployment(Hash),
            exec_disabling(Hash, Meta);
        {ok, Meta} -> {error, application_disabled, {Hash, Meta}}
    end.

exec_disabling(Hash, Meta) -> 
    blast_kv:insert(Hash ++ ":disabled", Meta),
    {ok, application_was_disabled, {Hash, Meta}}.
