-module(blast_yml_test).
-include_lib("eunit/include/eunit.hrl").


success_test() ->
	?assertMatch({ok,_}, blast_yml:read_file("example.yml")).


locate_test() ->
	{ok, L} = blast_yml:read_file("example.yml"),
	?assertMatch({ok, _}, blast_yml:locate_kind("Deployment",L)),
	?assertMatch({error, {_, notfound}}, blast_yml:locate_kind("naoexiste", L)),
	ok.

deploy_search_test() ->
	{ok, L} = blast_yml:read_file("example.yml"),
	{ok, Section} = blast_yml:locate_kind("Deployment", L),
	?assertMatch("vision", blast_yml:locate(["spec","template","metadata","labels","app"], Section)),
	?assertMatch("apps/v1", blast_yml:locate(["apiVersion"], Section)),	
	?assert(is_list( proplists:get_value("blast.client/locator", blast_yml:locate(["metadata", "annotations"], Section)))),	
	ok.

service_search_test() ->
	{ok, L} = blast_yml:read_file("example.yml"),
	{ok, Section} = blast_yml:locate_kind("Service", L),
	?assertMatch(2, erlang:length(Section)),
	ok.

validate_test() ->
	{ok, L} = file:read_file("example.yml"),
	?assertMatch(valid, blast_yml:validate_kube(L)),
	ok.

invalid_test() ->
	{ok, F} = file:read_file("fail.yml"),	
	?assertMatch(invalid, blast_yml:validate_kube(F)),	
	ok.

% list_containers_test() ->
% 	{ok, L} = blast_yml:read_file("example.yml"),
% 	{ok, Section} = blast_yml:locate_kind("Deployment", L),
% 	Containers = blast_yml:list_containers(Section),
% 	?assertMatch([{"blofeld", _}], blast_yml:list_containers_image(Containers)),
% 	ok.	