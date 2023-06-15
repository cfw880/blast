-module(blast_SUITE).
-include_lib("common_test/include/ct.hrl").

-compile(export_all).

-export([all/0,
    init_per_suite/1, end_per_suite/1,
    init_per_testcase/2,
    end_per_testcase/2]).




all() -> [posting, parsing].

init_per_suite(Cfg) ->
    {ok, T} = file:consult(?config(data_dir, Cfg) ++ "token.dat"),
    application:start(yamerl),
    [ {token_list, T} |Cfg ].

end_per_suite(_) -> ok.

init_per_testcase(parsing,Cfg) ->
    T = lists:min(yamerl_constr:file(?config(data_dir, Cfg) ++ "blast.yml")),
    [{blast, T} | Cfg].

end_per_testcase(_,_) -> ok.



posting(_) -> ok.

parsing(Cfg) -> 
    blast_file:parse(?config(blast, Cfg)).
