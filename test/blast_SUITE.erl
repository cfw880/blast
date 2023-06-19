-module(blast_SUITE).
-include_lib("common_test/include/ct.hrl").

-include_lib("eunit/include/eunit.hrl").

-compile(export_all).

-export([all/0,
    init_per_suite/1, end_per_suite/1,
    init_per_testcase/2,
    end_per_testcase/2]).




all() -> [posting, parsing, runner, make_url, kv, consul].

init_per_suite(Cfg) ->
    application:start(yamerl),
    inets:start(),
    application:ensure_all_started(ssl),

    {ok, T} = file:consult(?config(data_dir, Cfg) ++ "token.dat"),

    L = lists:min(yamerl_constr:file(?config(data_dir, Cfg) ++ "blast.yml")),

    [{token, T}, {file, L}|Cfg ].

end_per_suite(_) -> ok.


init_per_testcase(runner, Cfg) ->
    blast_kv:start_link({local, "/var/run/redis-server.sock"}),
    token = ets:new(token, [named_table, public]),
    config =  ets:new(config, [named_table, public]),

    [ets:insert(token, X) || X <- ?config(token, Cfg)],
    ets:insert(config, {source_url, "https://source-cont.integrati.cloud/api/v4/projects/{PROJECTID}/repository/files/{DEPLOYFILE}/raw?ref={REF}"}),
    Cfg;



init_per_testcase(make_url, Cfg) ->
    ets:new(config, [named_table, public]),
    ets:insert(config, {source_url, "https://source-cont.integrati.cloud/api/v4/projects/{PROJECTID}/repository/files/{DEPLOYFILE}/raw?ref={REF}"}),
    Cfg;


init_per_testcase(kv, Cfg) ->
    blast_kv:start_link({local, "/var/run/redis-server.sock"}),    
    Cfg;

init_per_testcase(consul, Cfg) ->
    [{consul, [{url, "http://172.16.10.62:8500/v1/"}, {token, "abde150e-3288-b881-8024-7465a1eb0fd6"}]} | Cfg];

init_per_testcase(_,Cfg) ->
    Cfg.

end_per_testcase(_,_) -> ok.



posting(_) -> ok.

parsing(Cfg) -> 
    blast_file:parse(?config(file, Cfg)).

runner(Cfg) ->
    {error, group_notfound, _} = blast_runner:validate(#{group => undefined, application => "teste"}),
    {error, projectid_notfound, _} = blast_runner:validate(#{projectid => 0, application => "teste"}),
    {error, deployfile_notfound, _} = blast_runner:validate(#{deployfile => undefined, application => "teste"}),
    {error, application_notfound, _} = blast_runner:validate(#{application =>  undefined, group => "teste"}),
    {error, group_token_notfound, _} = blast_runner:validate(#{application =>  "a", projectid => 2, deployfile => "aa", group => "aaa"}),

    R = blast_file:parse(?config(file, Cfg)),
    R2 = [blast_runner:validate(X) || X <- R],
    [blast_runner:run(X2) || X2 <- R2].


make_url(Cfg) ->
    [{source_url, Url}] = ets:lookup(config, source_url),

    blast_tools:make_url(Url, [{"{PROJECTID}", "41"}, {"{DEPLOYFILE}", "deploy/deploy.yml"}, {"{REF}", "test-01"}]).

kv(_) ->
    {ok, <<"OK">>} = blast_kv:insert("teste:meta", [#{a => 1}, {b,2}, 3]),
    {ok, [#{a := 1}, {b,2}, 3]} = blast_kv:read("teste:meta").

consul(Cfg) ->
    Opts = blast_consul:open(?config(consul, Cfg)),
    ?assertMatch({ok, _}, blast_consul:get_key("config/cluster", Opts)),
    ?assertMatch({error, {_, 404}}, blast_consul:get_key("notfound", Opts)).

