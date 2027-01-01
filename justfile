#!/usr/bin/env -S just --justfile

alias t := test

[group('check')]
check-flake:
    just --fmt
    nix fmt
    nix flake check

[group('dev')]
stage-changes:
    git reset
    git add --all

[group('update')]
update-flake:
    nix flake update
    just stage-changes

[group('test')]
test:
    nix run '.#example.test'
