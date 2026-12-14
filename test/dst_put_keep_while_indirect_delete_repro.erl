-module(dst_put_keep_while_indirect_delete_repro).

-include_lib("eunit/include/eunit.hrl").
-include("include/khepri.hrl").
-include("src/khepri_machine.hrl").
-include("test/helpers.hrl").

put_with_keep_while_indirect_delete_and_pattern_test() ->
    S0 = khepri_machine:init(?MACH_PARAMS()),
    Put = fun(Path, Payload, PutOpts, TreeOpts) ->
                  #put_v{args = #put_v1{path = Path,
                                        payload = Payload,
                                        put_options = PutOpts,
                                        tree_options = TreeOpts}}
          end,
    {S1, {ok, _}, _} = khepri_machine:apply(
                         ?META, Put([a], khepri_payload:data(1), #{}, #{}), S0),
    {S2, {ok, _}, _} = khepri_machine:apply(
                         ?META,
                         Put([b], khepri_payload:data(2),
                             #{keep_while => #{[a] => #if_has_data{}}}, #{}),
                         S1),
    {S3, {ok, Ret3}, _} = khepri_machine:apply(
                            ?META,
                            Put([a], khepri_payload:none(),
                                #{keep_while => #{}},
                                #{return_indirect_deletes => true}),
                            S2),
    ?assert(maps:is_key([a], Ret3)),
    ?assert(maps:is_key([b], Ret3)),

    {S4, {ok, #{}}, _} = khepri_machine:apply(
                           ?META,
                           Put([a, ?KHEPRI_WILDCARD_STAR], khepri_payload:data(9),
                               #{keep_while => #{}}, #{}),
                           S3),
    {S5, {ok, #{}}, _} = khepri_machine:apply(
                           ?META,
                           Put([missing, ?KHEPRI_WILDCARD_STAR], khepri_payload:data(9),
                               #{keep_while => #{}}, #{}),
                           S4),
    ?assertNot(maps:is_key([missing], khepri_machine:get_keep_while_conds(S5))),

    {S6, {ok, _}, _} = khepri_machine:apply(
                         ?META, Put([g], khepri_payload:data(1), #{}, #{}), S0),
    {S7, {ok, _}, _} = khepri_machine:apply(
                         ?META, Put([p, x], khepri_payload:data(1), #{}, #{}), S6),
    {S8, {ok, _}, _} = khepri_machine:apply(
                         ?META, Put([p, y], khepri_payload:data(2), #{}, #{}), S7),
    KW = #{[g] => #if_node_exists{}},
    {S9, {ok, _}, _} = khepri_machine:apply(
                         ?META,
                         Put([p, ?KHEPRI_WILDCARD_STAR], khepri_payload:data(9),
                             #{keep_while => KW}, #{}),
                         S8),
    KWs = khepri_machine:get_keep_while_conds(S9),
    ?assertEqual(KW, maps:get([p, x], KWs)),
    ?assertEqual(KW, maps:get([p, y], KWs)),
    ok.
