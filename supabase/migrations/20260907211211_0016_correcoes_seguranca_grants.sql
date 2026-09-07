-- O Supabase concede EXECUTE a anon/authenticated diretamente por padrão em
-- toda função nova (ALTER DEFAULT PRIVILEGES), não só via PUBLIC. A migração
-- anterior revogou apenas de PUBLIC e não teve efeito nessas roles — corrige
-- revogando explicitamente de anon e authenticated também.

revoke execute on function definir_atualizado_em() from anon, authenticated;
revoke execute on function calcular_subtotal_item() from anon, authenticated;
revoke execute on function recalcular_total_pedido_ao_mudar_itens() from anon, authenticated;
revoke execute on function recalcular_total_pedido_ao_mudar_desconto_frete() from anon, authenticated;
revoke execute on function criar_variacao_padrao() from anon, authenticated;
revoke execute on function definir_numero_pedido() from anon, authenticated;
revoke execute on function impedir_alteracao_preco_produto() from anon, authenticated;
revoke execute on function impedir_alteracao_preco_variacao() from anon, authenticated;
revoke execute on function impedir_alteracao_direta_estoque() from anon, authenticated;
revoke execute on function popular_permissoes_padrao() from anon, authenticated;
revoke execute on function registrar_auditoria_mutacao() from anon, authenticated;
revoke execute on function verificar_pedido_editavel() from anon, authenticated;
revoke execute on function verificar_permissoes_atualizacao_pedido() from anon, authenticated;
revoke execute on function verificar_transicao_pedido() from anon, authenticated;

revoke execute on function proximo_numero_pedido(uuid) from anon, authenticated;
revoke execute on function recalcular_total_pedido(uuid) from anon, authenticated;
revoke execute on function registrar_movimentacao_estoque(uuid, tipo_movimentacao_estoque, integer, origem_movimentacao_estoque, uuid, text) from anon, authenticated;

revoke execute on function e_superadmin() from anon;
revoke execute on function loja_do_usuario() from anon;
revoke execute on function papel_do_usuario() from anon;
revoke execute on function tem_permissao(chave_permissao) from anon;
revoke execute on function registrar_acesso_loja(uuid, text) from anon;
revoke execute on function ajustar_estoque_manual(uuid, tipo_movimentacao_estoque, integer, text) from anon;
