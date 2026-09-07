create table movimentacoes_estoque (
  id uuid primary key default gen_random_uuid(),
  loja_id uuid not null references lojas(id) on delete cascade,
  variacao_id uuid not null references variacoes(id) on delete cascade,
  tipo tipo_movimentacao_estoque not null,
  quantidade integer not null check (quantidade > 0),
  saldo_apos integer not null check (saldo_apos >= 0),
  origem origem_movimentacao_estoque not null,
  pedido_id uuid,
  justificativa text,
  usuario_id uuid references auth.users(id),
  criado_em timestamptz not null default now()
);

alter table movimentacoes_estoque enable row level security;
create index movimentacoes_estoque_loja_id_idx on movimentacoes_estoque (loja_id);
create index movimentacoes_estoque_variacao_id_idx on movimentacoes_estoque (variacao_id);
create index movimentacoes_estoque_pedido_id_idx on movimentacoes_estoque (pedido_id);

-- centraliza toda alteração de estoque: atualiza o saldo da variação e grava
-- a movimentação de forma atômica (lock de linha evita corrida em concorrência)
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

  update variacoes set estoque = v_novo_saldo where id = p_variacao_id;

  insert into movimentacoes_estoque (loja_id, variacao_id, tipo, quantidade, saldo_apos, origem, pedido_id, justificativa, usuario_id)
  values (v_loja_id, p_variacao_id, p_tipo, p_quantidade, v_novo_saldo, p_origem, p_pedido_id, p_justificativa, auth.uid());
end;
$$;

-- movimentações são histórico imutável: sem política de update/delete,
-- então RLS nega essas operações por padrão para todo mundo
create policy movimentacoes_estoque_select on movimentacoes_estoque
for select
using (e_superadmin() or (loja_id = loja_do_usuario() and tem_permissao('estoque.ver')));

create policy movimentacoes_estoque_insert on movimentacoes_estoque
for insert
with check (e_superadmin() or (loja_id = loja_do_usuario() and tem_permissao('estoque.ajustar')));
