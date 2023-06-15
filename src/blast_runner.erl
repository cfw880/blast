-module(blast_runner).
-export([execute/6]).

execute(undefined,_,_,_,_,_) -> {error, "Group nao definido"};

execute(_,0,_,_,_,_) -> {error, "ProjectId nao definido"};

execute(_,_,undefined,_,_,) -> {error, "DeployFile nao definido"};

execute(_,_,_,_,undefined,_) -> {error, "Application nao definido"};

execute(Group,ProjectId,Ref,DeployFile,Application,Nounce) -> ok.