-module(blast_SUITE).
-include_lib("common_test/include/ct.hrl").

-compile(export_all).

-export([all/0,
    init_per_suite/1, end_per_suite/1,
    init_per_testcase/2,
    end_per_testcase/2]).




all() -> [posting, parsing, runner].

init_per_suite(Cfg) ->
    application:start(yamerl),
    {ok, T} = file:consult(?config(data_dir, Cfg) ++ "token.dat"),
    L = lists:min(yamerl_constr:file(?config(data_dir, Cfg) ++ "blast.yml")),

    [{blast, L}, {token_list, T} |Cfg ].

end_per_suite(_) -> ok.

init_per_testcase(_,Cfg) ->
    Cfg.

end_per_testcase(_,_) -> ok.



posting(_) -> ok.

parsing(Cfg) -> 
    blast_file:parse(?config(blast, Cfg)).

runner(Cfg) ->
    {error, group_notfound, _} = blast_runner:execute(#{group => undefined, application => "teste"}),
    {error, projectid_notfound, _} = blast_runner:execute(#{projectid => 0, application => "teste"}),
    {error, deployfile_notfound, _} = blast_runner:execute(#{deployfile => undefined, application => "teste"}),
    {error, application_notfound, _} = blast_runner:execute(#{application =>  undefined, group => "teste"}),
    
    R = blast_file:parse(?config(blast, Cfg)),
    [blast_runner:validate(X) || X <- R].