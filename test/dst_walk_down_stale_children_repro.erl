-module(dst_walk_down_stale_children_repro).

-include_lib("eunit/include/eunit.hrl").
-include("include/khepri.hrl").
-include("src/khepri_machine.hrl").
-include("test/helpers.hrl").

delete_wildcard_cascading_keep_while_sibling_no_crash_test() ->
    S0 = khepri_machine:init(?MACH_PARAMS()),
    Put = fun(Path, Data, PutOpts) ->
                  #put_v{args = #put_v1{path = Path,
                                        payload = khepri_payload:data(Data),
                                        put_options = PutOpts}}
          end,
    Del = fun(Path) ->
                  #delete_v{args = #delete_v1{path = Path}}
          end,
    {S1, {ok, _}, _} = khepri_machine:apply(?META, Put([a, a], 1, #{}), S0),
    {S2, {ok, _}, _} = khepri_machine:apply(?META, Put([b, a], 2, #{}), S1),
    {S3, {ok, _}, _} = khepri_machine:apply(
                         ?META,
                         Put([a], 10, #{keep_while => #{[b, a] => #if_node_exists{}}}),
                         S2),
    {S4, {ok, _}, _} = khepri_machine:apply(
                         ?META,
                         Put([b], 20, #{keep_while => #{[a, a] => #if_node_exists{}}}),
                         S3),
    {S5, {ok, _}, _} = khepri_machine:apply(
                         ?META, Del([?KHEPRI_WILDCARD_STAR, a]), S4),
    {ok, Remaining} = khepri_tree:find_matching_nodes(
                        khepri_machine:get_tree(S5),
                        [?KHEPRI_WILDCARD_STAR_STAR],
                        #{props_to_return => [payload]}),
    ?assertEqual(#{}, Remaining),
    ok.
