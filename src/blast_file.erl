-module(blast_file).

-export([parse/1]).

parse(Data) ->
    parse_item(Data).

parse_item([H|T]) ->
    Group       = list_to_atom(proplists:get_value("group", H, "undefined")),
    ProjectId   = proplists:get_value("project_id", H, 0),
    Ref         = proplists:get_value("ref", H, "master"),
    DeployFile  = proplists:get_value("deploy_file", H, undefined),
    Application = proplists:get_value("application", H, undefined),
    Nounce      = proplists:get_value("nounce", H, 1),

    blast_runner:execute(Group, ProjectId, Ref, DeployFile, Application, Nounce),

    parse_item(T);
parse_item([]) -> ok.


