-module(dst_if_data_matches_keep_while_repro).

-include_lib("eunit/include/eunit.hrl").
-include("include/khepri.hrl").
-include("src/khepri_machine.hrl").
-include("test/helpers.hrl").

keep_while_with_if_data_matches_must_not_crash_test() ->
    S0 = khepri_machine:init(?MACH_PARAMS()),
    Put = fun(Path, Data, PutOpts) ->
                  #put_v{args = #put_v1{path = Path,
                                        payload = khepri_payload:data(Data),
                                        put_options = PutOpts}}
          end,
    {S1, {ok, _}, _} = khepri_machine:apply(?META, Put([a], 1, #{}), S0),
    KW = #{[a] => #if_data_matches{pattern = 1}},
    {S2, {ok, _}, _} = khepri_machine:apply(
                         ?META, Put([b], 2, #{keep_while => KW}), S1),
    {S3, {ok, _}, _} = khepri_machine:apply(?META, Put([a], 2, #{}), S2),
    {ok, Remaining} = khepri_tree:find_matching_nodes(
                        khepri_machine:get_tree(S3),
                        [?KHEPRI_WILDCARD_STAR_STAR],
                        #{props_to_return => [payload]}),
    ?assertNot(maps:is_key([b], Remaining)),
    ?assertEqual(#{data => 2}, maps:get([a], Remaining)),
    ok.
