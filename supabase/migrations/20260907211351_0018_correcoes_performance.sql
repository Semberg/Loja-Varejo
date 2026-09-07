create index movimentacoes_estoque_usuario_id_idx on movimentacoes_estoque (usuario_id);

-- (select auth.uid()) é avaliado uma vez por consulta, não uma vez por linha
drop policy usuarios_loja_select on usuarios_loja;
create policy usuarios_loja_select on usuarios_loja
for select
using (
  e_superadmin()
  or user_id = (select auth.uid())
  or (loja_id = loja_do_usuario() and tem_permissao('usuarios.gerenciar'))
);

drop policy pedidos_select on pedidos;
create policy pedidos_select on pedidos
for select
using (
  e_superadmin()
  or (loja_id = loja_do_usuario() and (tem_permissao('pedidos.ver_todos') or vendedor_id = (select auth.uid())))
);

drop policy pedido_itens_select on pedido_itens;
create policy pedido_itens_select on pedido_itens
for select
using (
  e_superadmin()
  or exists (
    select 1 from pedidos p
    where p.id = pedido_itens.pedido_id
      and p.loja_id = loja_do_usuario()
      and (tem_permissao('pedidos.ver_todos') or p.vendedor_id = (select auth.uid()))
  )
);
