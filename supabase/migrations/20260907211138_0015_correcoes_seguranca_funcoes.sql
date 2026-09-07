-- 1) Corrige search_path mutável (WARN do advisor) nas funções que não tinham
create or replace function definir_atualizado_em()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  new.atualizado_em = now();
  return new;
end;
$$;

create or replace function calcular_subtotal_item()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  new.subtotal := new.quantidade * new.preco_unitario;
  return new;
end;
$$;

create or replace function recalcular_total_pedido_ao_mudar_itens()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  perform recalcular_total_pedido(coalesce(new.pedido_id, old.pedido_id));
  return coalesce(new, old);
end;
$$;

create or replace function recalcular_total_pedido_ao_mudar_desconto_frete()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  if new.desconto is distinct from old.desconto or new.valor_frete is distinct from old.valor_frete then
    perform recalcular_total_pedido(new.id);
  end if;
  return new;
end;
$$;

-- 2) registrar_movimentacao_estoque não validava permissão nem posse da loja,
-- e o PostgREST expõe toda função pública como RPC por padrão: qualquer
-- usuário autenticado conseguiria chamar diretamente e alterar o estoque de
-- QUALQUER loja. Trava a alteração direta de variacoes.estoque fora dessa
-- função (via flag de transação) e cria um wrapper seguro para uso manual.

create or replace function impedir_alteracao_direta_estoque()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  if new.estoque is distinct from old.estoque
     and coalesce(current_setting('nexcom.ajuste_interno', true), 'false') <> 'true' then
    raise exception 'O estoque só pode ser alterado por uma movimentação registrada.';
  end if;
  return new;
end;
$$;

create trigger variacoes_impedir_alteracao_direta_estoque
before update on variacoes
for each row execute function impedir_alteracao_direta_estoque();

create or replace function registrar_movimentacao_estoque(
  p_variacao_id uuid,
  p_tipo tipo_movimentacao_estoque,
  p_quantidade integer,
  p_origem origem_movimentacao_estoque,
  p_pedido_id uuid default null,
  p_justificativa text default null
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_loja_id uuid;
  v_estoque_atual integer;
  v_novo_saldo integer;
begin
  select p.loja_id, v.estoque into v_loja_id, v_estoque_atual
  from variacoes v
  join produtos p on p.id = v.produto_id
  where v.id = p_variacao_id
  for update of v;

  if v_loja_id is null then
    raise exception 'Variação não encontrada.';
  end if;

  if p_tipo in ('entrada', 'estorno') then
    v_novo_saldo := v_estoque_atual + p_quantidade;
  else
    v_novo_saldo := v_estoque_atual - p_quantidade;
  end if;

  if v_novo_saldo < 0 then
    raise exception 'Estoque insuficiente para a variação %.', p_variacao_id;
  end if;

  perform set_config('nexcom.ajuste_interno', 'true', true);
  update variacoes set estoque = v_novo_saldo where id = p_variacao_id;
  perform set_config('nexcom.ajuste_interno', 'false', true);

  insert into movimentacoes_estoque (loja_id, variacao_id, tipo, quantidade, saldo_apos, origem, pedido_id, justificativa, usuario_id)
  values (v_loja_id, p_variacao_id, p_tipo, p_quantidade, v_novo_saldo, p_origem, p_pedido_id, p_justificativa, auth.uid());
end;
$$;

-- wrapper seguro para ajuste manual de estoque (item 10 da ordem de implementação),
-- o único caminho que a aplicação deve chamar diretamente
create or replace function ajustar_estoque_manual(
  p_variacao_id uuid,
  p_tipo tipo_movimentacao_estoque,
  p_quantidade integer,
  p_justificativa text default null
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_loja_id uuid;
begin
  if p_tipo = 'estorno' then
    raise exception 'Estorno só pode ser gerado automaticamente pelo cancelamento de um pedido.';
  end if;

  select p.loja_id into v_loja_id
  from variacoes v
  join produtos p on p.id = v.produto_id
  where v.id = p_variacao_id;

  if v_loja_id is null then
    raise exception 'Variação não encontrada.';
  end if;

  if not e_superadmin() then
    if v_loja_id <> loja_do_usuario() then
      raise exception 'Você não tem acesso a esta loja.';
    end if;
    if not tem_permissao('estoque.ajustar') then
      raise exception 'Você não tem permissão para ajustar o estoque.';
    end if;
  end if;

  perform registrar_movimentacao_estoque(p_variacao_id, p_tipo, p_quantidade, 'manual', null, p_justificativa);
end;
$$;

-- 3) Tranca o acesso via RPC público às funções que são só de uso interno
-- (gatilhos e helpers de baixo nível), e restringe as demais ao mínimo
-- necessário. Funções do tipo "trigger" já são bloqueadas pelo Postgres
-- fora do contexto de gatilho, mas revogamos aqui também por defesa em
-- profundidade.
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

grant execute on function e_superadmin() to authenticated;
grant execute on function loja_do_usuario() to authenticated;
grant execute on function papel_do_usuario() to authenticated;
grant execute on function tem_permissao(chave_permissao) to authenticated;
grant execute on function registrar_acesso_loja(uuid, text) to authenticated;
grant execute on function ajustar_estoque_manual(uuid, tipo_movimentacao_estoque, integer, text) to authenticated;
-- obter_vitrine já tem grant explícito para anon e authenticated desde a migração anterior
