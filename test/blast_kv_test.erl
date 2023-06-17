-module(blast_kv_test).
-include_lib("eunit/include/eunit.hrl").

ping_test() ->
    blast_kv:start_link({local, "/var/run/redis-server.sock"}),
    ?assert(blast_kv:is_connected()).