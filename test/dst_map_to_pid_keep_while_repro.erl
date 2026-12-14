-module(dst_map_to_pid_keep_while_repro).

-include_lib("eunit/include/eunit.hrl").
-include("include/khepri.hrl").
-include("src/khepri_machine.hrl").
-include("test/helpers.hrl").

updating_map_keep_while_to_pid_must_clean_revidx_test() ->
    S0 = khepri_machine:init(?MACH_PARAMS()),
    Put = fun(Path, Data, PutOpts) ->
                  #put_v{args = #put_v1{path = Path,
                                        payload = khepri_payload:data(Data),
                                        put_options = PutOpts}}
          end,
    {S1, {ok, _}, _} = khepri_machine:apply(?META, Put([a], 1, #{}), S0),
    {S2, {ok, _}, _} = khepri_machine:apply(
                         ?META,
                         Put([b], 2, #{keep_while => #{[a] => #if_node_exists{}}}),
                         S1),
    {S3, {ok, _}, _} = khepri_machine:apply(
                         ?META, Put([b], 3, #{keep_while => self()}), S2),
    {S4, {ok, _}, _} = khepri_machine:apply(?META, Put([a], 99, #{}), S3),
    {ok, Res} = khepri_tree:find_matching_nodes(
                  khepri_machine:get_tree(S4), [b],
                  #{props_to_return => [payload]}),
    ?assertEqual(#{[b] => #{data => 3}}, Res),
    ok.
