-- PUBLIC ainda concedia EXECUTE por padrão (grant implícito do Postgres em
-- toda função nova), o que reabria acesso para anon/authenticated mesmo após
-- revogar diretamente dessas roles. Revoga de PUBLIC em todas as funções que
-- não devem ser RPC livre, e mantém apenas os grants explícitos necessários.

revoke execute on function definir_atualizado_em() from public;
revoke execute on function calcular_subtotal_item() from public;
revoke execute on function recalcular_total_pedido_ao_mudar_itens() from public;
revoke execute on function recalcular_total_pedido_ao_mudar_desconto_frete() from public;
revoke execute on function criar_variacao_padrao() from public;
revoke execute on function definir_numero_pedido() from public;
revoke execute on function impedir_alteracao_preco_produto() from public;
revoke execute on function impedir_alteracao_preco_variacao() from public;
revoke execute on function impedir_alteracao_direta_estoque() from public;
revoke execute on function popular_permissoes_padrao() from public;
revoke execute on function registrar_auditoria_mutacao() from public;
revoke execute on function verificar_pedido_editavel() from public;
revoke execute on function verificar_permissoes_atualizacao_pedido() from public;
revoke execute on function verificar_transicao_pedido() from public;
revoke execute on function proximo_numero_pedido(uuid) from public;
revoke execute on function recalcular_total_pedido(uuid) from public;
revoke execute on function registrar_movimentacao_estoque(uuid, tipo_movimentacao_estoque, integer, origem_movimentacao_estoque, uuid, text) from public;
revoke execute on function e_superadmin() from public;
revoke execute on function loja_do_usuario() from public;
revoke execute on function papel_do_usuario() from public;
revoke execute on function tem_permissao(chave_permissao) from public;
revoke execute on function registrar_acesso_loja(uuid, text) from public;
revoke execute on function ajustar_estoque_manual(uuid, tipo_movimentacao_estoque, integer, text) from public;

-- reafirma os grants explícitos necessários (redundante se já existirem, garante estado final correto)
grant execute on function e_superadmin() to authenticated;
grant execute on function loja_do_usuario() to authenticated;
grant execute on function papel_do_usuario() to authenticated;
grant execute on function tem_permissao(chave_permissao) to authenticated;
grant execute on function registrar_acesso_loja(uuid, text) to authenticated;
grant execute on function ajustar_estoque_manual(uuid, tipo_movimentacao_estoque, integer, text) to authenticated;
