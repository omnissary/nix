#!/usr/bin/env bash

source common.sh

TODO_NixOS
enableFeatures ca-derivations

testPartialOutputChecks() {
    local work="$TEST_ROOT/$1"
    local storeDir="$work/store"
    local seed="local?store=$storeDir&state=$work/seed-state"
    local donor="$seed&real=$work/seed-paths"
    local receiver="local?store=$storeDir&state=$work/receiver-state"
    local marker="$work/refer-to-out"
    local drv out lib

    mkdir -p "$work"
    drv=$(nix-instantiate --store "$seed" partial-output-checks.nix --argstr marker "$marker")
    nix build --store "$seed" --no-link --no-substitute "$drv^*"
    out=$(nix path-info --store "$seed" "$drv^out")
    lib=$(nix path-info --store "$seed" "$drv^lib")
    mv "$storeDir" "$work/seed-paths"

    nix copy --store "$receiver" --from "$donor" --no-check-sigs "$drv" "$drv^out"
    [[ $(nix path-info --store "$receiver" "$drv^out") == "$out" ]]
    [[ ! -e "$lib" ]]
    nix build --store "$receiver" --no-link --no-substitute "$drv^lib"
    nix build --store "$receiver" --no-link --no-substitute --rebuild "$drv^lib"
    mv "$storeDir" "$work/receiver-paths"
    mv "$work/receiver-state" "$work/success-state"

    # Keep the derivation and the copied out unchanged. On this run, the builder
    # writes an actual reference into the lib output.
    touch "$marker"
    nix copy --store "$receiver" --from "$donor" --no-check-sigs "$drv" "$drv^out"
    [[ ! -e "$lib" ]]
    expectStderr 1 nix build --store "$receiver" --no-link --no-substitute "$drv^lib" \
        | grepQuiet 'is not allowed to refer to the following paths'
}

NIX_TESTS_CA_BY_DEFAULT=0 testPartialOutputChecks input-addressed
NIX_TESTS_CA_BY_DEFAULT=1 testPartialOutputChecks content-addressed
