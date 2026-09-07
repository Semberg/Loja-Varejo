-- valida a máquina de estados do pedido e executa baixa/estorno de estoque
create or replace function verificar_transicao_pedido()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  item record;
  v_estoque_atual integer;
  transicoes_validas jsonb := '{
    "recebido": ["em_separacao", "cancelado"],
    "em_separacao": ["aguardando_pagamento", "a_caminho", "pronto_retirada", "cancelado"],
    "aguardando_pagamento": ["a_caminho", "pronto_retirada", "cancelado"],
    "a_caminho": ["concluido", "cancelado"],
    "pronto_retirada": ["concluido", "cancelado"]
  }'::jsonb;
begin
  if not (transicoes_validas -> old.status::text) ? new.status::text then
    raise exception 'Transição de status inválida: % para %.', old.status, new.status;
  end if;

  -- baixa automática de estoque ao entrar em separação
  if new.status = 'em_separacao' and old.status = 'recebido' then
    for item in select variacao_id, quantidade from pedido_itens where pedido_id = new.id
    loop
      select estoque into v_estoque_atual from variacoes where id = item.variacao_id for update;
      if v_estoque_atual < item.quantidade then
        raise exception 'Estoque insuficiente para a variação % ao iniciar a separação do pedido.', item.variacao_id;
      end if;
    end loop;

    for item in select variacao_id, quantidade from pedido_itens where pedido_id = new.id
    loop
      perform registrar_movimentacao_estoque(item.variacao_id, 'saida', item.quantidade, 'pedido', new.id, 'Baixa automática ao iniciar separação do pedido');
    end loop;
  end if;

  -- estorno de estoque ao cancelar, só se já havia baixa (a partir de em_separacao em diante)
  if new.status = 'cancelado' then
    if old.status <> 'recebido' then
      for item in select variacao_id, quantidade from pedido_itens where pedido_id = new.id
      loop
        perform registrar_movimentacao_estoque(item.variacao_id, 'estorno', item.quantidade, 'pedido', new.id, 'Estorno por cancelamento do pedido');
      end loop;
    end if;
    new.cancelado_em := now();
  end if;

  return new;
end;
$$;

create trigger pedidos_verificar_transicao
before update on pedidos
for each row
when (old.status is distinct from new.status)
execute function verificar_transicao_pedido();

-- aplica as permissões granulares de edição/cancelamento/desconto e bloqueia
-- qualquer alteração em pedido já concluído ou cancelado
create or replace function verificar_permissoes_atualizacao_pedido()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if e_superadmin() then
    return new;
  end if;

  if old.status in ('concluido', 'cancelado') then
    raise exception 'Pedido % não pode ser alterado.', old.status;
  end if;

  if new.status is distinct from old.status and new.status = 'cancelado' then
    if not tem_permissao('pedidos.cancelar') then
      raise exception 'Você não tem permissão para cancelar pedidos.';
    end if;
  elsif new.desconto is distinct from old.desconto then
    if not tem_permissao('pedidos.dar_desconto') then
      raise exception 'Você não tem permissão para dar desconto em pedidos.';
    end if;
  else
    if not tem_permissao('pedidos.editar') then
      raise exception 'Você não tem permissão para editar pedidos.';
    end if;
  end if;

  return new;
end;
$$;

create trigger pedidos_verificar_permissoes
before update on pedidos
for each row execute function verificar_permissoes_atualizacao_pedido();

-- bloqueia alteração de itens de pedido já concluído ou cancelado
create or replace function verificar_pedido_editavel()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_status status_pedido;
begin
  select status into v_status from pedidos where id = coalesce(new.pedido_id, old.pedido_id);
  if v_status in ('concluido', 'cancelado') then
    raise exception 'Não é possível alterar itens de um pedido %.', v_status;
  end if;
  return coalesce(new, old);
end;
$$;

create trigger pedido_itens_verificar_editavel
before insert or update or delete on pedido_itens
for each row execute function verificar_pedido_editavel();
