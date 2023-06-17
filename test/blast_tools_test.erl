-module(blast_tools_test).
-include_lib("eunit/include/eunit.hrl").

hash_test() ->
    ?assertMatch("50/tag-1/0", blast_tools:hash(#{projectid => 50, ref => "tag-1", nounce => 0})).


censor_test() ->
    ?assertMatch(#{}, blast_tools:censor(#{token => "a"})).


