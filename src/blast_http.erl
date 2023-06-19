-module(blast_http).

-export([
    make_url/2,
    download_file/2,
    http_exec/2,
    http_exec/3,
    http_exec/5
]).

make_url(Template, [{K,V} | T]) ->
        make_url(
            re:replace(Template, K, V, [{return, list}])
        , T);
make_url(T, []) -> T.
    
download_file(Header, Url) ->
        http_exec(Header, Url).

http_exec(Header, Url) ->
        case httpc:request(get, {Url, Header}, [{ssl, [{verify, verify_none}]}], []) of
            {ok, {{_, 200, _}, _, Body}} -> {ok, Body};
            {ok, {{_, Err, _}, _, _}} -> {error, {Url, Err}};
            {error, Err} -> {error, Err}
        end.

http_exec(get, Header, Url) ->
        case httpc:request(get, {Url, Header}, [{ssl, [{verify, verify_none}]}], []) of
            {ok, {{_, 200, _}, _, Body}} -> {ok, Body};
            {ok, {{_, Err, _}, _, _}} -> {error, {Url, Err}};
            {error, Err} -> {error, Err}
        end.


http_exec(post, Type, Header, Url, Body) ->
        case httpc:request(post, {Url, Header, Type, Body}, [{ssl, [{verify, verify_none}]}], []) of
            {ok, {{_, 200, _}, _, Body}} -> {ok, Body};
            {ok, {{_, Err, _}, _, _}} -> {error, {Url, Err}};
            {error, Err} -> {error, Err}
        end.