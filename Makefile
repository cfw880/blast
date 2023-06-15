PROJECT = blast
PROJECT_DESCRIPTION = New project
PROJECT_VERSION = 0.1.0

DEPS = cowboy yamerl

dep_cowboy_commit = 2.10.0

BUILD_DEPS += relx
include erlang.mk
