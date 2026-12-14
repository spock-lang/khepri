-module(dst_handle_branch_stale_child_repro).

-include_lib("eunit/include/eunit.hrl").
-include("include/khepri.hrl").
-include("src/khepri_machine.hrl").
-include("test/helpers.hrl").

delete_star_star_must_not_resurrect_or_crash_test() ->
    S0 = khepri_machine:init(?MACH_PARAMS()),
    Put = fun(Path, Data) ->
                  #put_v{args = #put_v1{path = Path,
                                        payload = khepri_payload:data(Data)}}
          end,
    Del = fun(Path) ->
                  #delete_v{args = #delete_v1{path = Path}}
          end,
    {S1, {ok, _}, _} = khepri_machine:apply(?META, Put([a, c], 1), S0),
    {S2, {ok, _}, _} = khepri_machine:apply(?META, Put([a, b, c], 2), S1),
    {S3, {ok, _}, _} = khepri_machine:apply(
                         ?META, Del([?KHEPRI_WILDCARD_STAR_STAR, c]), S2),
    {ok, Remaining} = khepri_tree:find_matching_nodes(
                        khepri_machine:get_tree(S3),
                        [?KHEPRI_WILDCARD_STAR_STAR],
                        #{props_to_return => [payload]}),
    ?assertNot(maps:is_key([a, c], Remaining)),
    ?assertNot(maps:is_key([a, b, c], Remaining)),

    {S4, {ok, _}, _} = khepri_machine:apply(?META, Put([a, c, c], 1), S0),
    {S5, {ok, _}, _} = khepri_machine:apply(?META, Put([a, c], 2), S4),
    {S6, {ok, _}, _} = khepri_machine:apply(?META, Put([a, b, c], 3), S5),
    {S7, {ok, _}, _} = khepri_machine:apply(
                         ?META, Del([?KHEPRI_WILDCARD_STAR_STAR, c]), S6),
    {ok, Remaining2} = khepri_tree:find_matching_nodes(
                         khepri_machine:get_tree(S7),
                         [?KHEPRI_WILDCARD_STAR_STAR],
                         #{props_to_return => [payload]}),
    ?assertNot(maps:is_key([a, c], Remaining2)),
    ?assertNot(maps:is_key([a, c, c], Remaining2)),
    ?assertNot(maps:is_key([a, b, c], Remaining2)),
    ok.
