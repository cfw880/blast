-module(blast_consul).

-define(BLAST_KV_PREFIX, "kv/infra/blast/").

-export([
    open/0,
    open/1,
    get_key/2
    ]).

open() ->
    {ok, Opts} = application:get_env(blast, consul),
    open(Opts).

open(Opts) ->
    Opts.


get_key(K, Opts) ->
    blast_http:http_exec(get, [{"X-Consul-Token", proplists:get_value(token, Opts)}],
    proplists:get_value(url, Opts) ++ ?BLAST_KV_PREFIX ++ K ++ "?raw=true").


