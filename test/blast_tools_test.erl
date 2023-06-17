-module(blast_tools_test).
-include_lib("eunit/include/eunit.hrl").

hash_test() ->
    ?assertMatch("50/tag-1", blast_tools:hash(#{projectid => 50, ref => "tag-1"})).


censor_test() ->
    ?assertMatch(#{}, blast_tools:censor(#{token => "a"})).


make_url_test() ->
    ?assertMatch("X-Y", blast_tools:make_url("{A}-{B}", [{"{A}", "X"}, {"{B}", "Y"}])).

which_tier_test() ->
    ?assertMatch(tier_prd, blast_tools:which_tier("tag-a-final")),
    ?assertMatch(tier_hml, blast_tools:which_tier("tag-a-hml")),
    ?assertMatch(tier_dev, blast_tools:which_tier("tag-a")).