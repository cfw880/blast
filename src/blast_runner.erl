-module(blast_runner).
-export([validate/1]).

validate(#{group := undefined} = M) -> {error, group_notfound, M};

validate(#{projectid := 0} = M) -> {error, projectid_notfound, M};

validate(#{deployfile := undefined} = M) -> {error, deployfile_notfound, M};

validate(#{application := undefined} = M) -> {error, application_notfound, M};

validate(Data) -> {ok, Data}.