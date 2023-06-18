-module(blast_tools).

-export([hash/1, censor/1]).
-export([make_url/2, download_file/2, which_tier/1, to_str/1]).

-spec hash(map()) -> string().
hash(D) -> 
    ProjId = to_str(maps:get(projectid, D)),
    Ref    = maps:get(ref, D),
    Nounce = to_str(maps:get(nounce,D)),
%    base64:encode(crypto:hash(md5, term_to_binary(D))).
    lists:flatten(io_lib:format("~s/~s/~s", [ProjId, Ref, Nounce])).

censor(M) ->
    maps:remove(token, M).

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
    
    
which_tier(Tag) ->
        case re:run(Tag, "-final$", []) of
            nomatch ->
                case re:run(Tag, "-hml$", []) of
                    nomatch -> tier_dev;
                    {match, _} -> tier_hml
                end;
            {match, _} -> tier_prd
        end.
        
to_str(S) when is_list(S) -> S;
to_str(S) when is_integer(S) -> integer_to_list(S);
to_str(S) when is_binary(S) -> binary_to_list(S).


select_cluster_by_tier(ProjGroup, Tier) ->
    
