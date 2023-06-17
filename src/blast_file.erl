-module(blast_file).

-export([parse/1]).

parse(Data) ->
    parse_item(Data, []).

parse_item([H|T], Acc) ->
    R = #{
        group => list_to_atom(proplists:get_value("group", H, "undefined")),
        projectid => proplists:get_value("project_id", H, 0),
        ref => proplists:get_value("ref", H, "master"),
        deployfile => proplists:get_value("deploy_file", H, undefined),
        application => proplists:get_value("application", H, undefined),
        nounce => proplists:get_value("nounce", H, 0),
        preload_img_policy => list_to_atom(proplists:get_value("preload_img_policy", H, "undefined")),
        state => proplists:get_value("state", H, "enable")
    },
    parse_item(T,  [R |Acc]);

parse_item([], Acc) -> Acc.


