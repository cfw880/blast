-module(blast_http_test).
-include_lib("eunit/include/eunit.hrl").


make_url_test() ->
    ?assertMatch("X-Y", blast_tools:make_url("{A}-{B}", [{"{A}", "X"}, {"{B}", "Y"}])).

which_tier_test() ->
    ?assertMatch(tier_prd, blast_tools:which_tier("tag-a-final")),
    ?assertMatch(tier_hml, blast_tools:which_tier("tag-a-hml")),
    ?assertMatch(tier_dev, blast_tools:which_tier("tag-a")).