-module(blast_runner_test).
-include_lib("eunit/include/eunit.hrl").


which_tier_test() ->
    ?assertMatch(tier_dev, blast_tools:which_tier("a-1")),
    ?assertMatch(tier_dev, blast_tools:which_tier("aaaaa")),
    ?assertMatch(tier_hml, blast_tools:which_tier("a-hml")),
    ?assertMatch(tier_prd, blast_tools:which_tier("test-1.0.0-C-final")).

