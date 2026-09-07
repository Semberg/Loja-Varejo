-- contador de numeração sequencial por loja; tabela interna, sem política
-- (só acessível através da função abaixo, security definer)
create table contadores_pedido (
  loja_id uuid primary key references lojas(id) on delete cascade,
  ultimo_numero integer not null default 0
);

alter table contadores_pedido enable row level security;

create or replace function proximo_numero_pedido(p_loja_id uuid)
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
  v_numero integer;
begin
  insert into contadores_pedido (loja_id, ultimo_numero)
  values (p_loja_id, 1)
  on conflict (loja_id) do update set ultimo_numero = contadores_pedido.ultimo_numero + 1
  returning ultimo_numero into v_numero;

  return v_numero;
end;
$$;

create table pedidos (
  id uuid primary key default gen_random_uuid(),
  loja_id uuid not null references lojas(id) on delete cascade,
  numero integer not null,
  cliente_id uuid references clientes(id) on delete set null,
  status status_pedido not null default 'recebido',
  forma_pagamento forma_pagamento not null,
  valor_frete numeric(10,2) not null default 0 check (valor_frete >= 0),
  desconto numeric(10,2) not null default 0 check (desconto >= 0),
  total numeric(10,2) not null default 0 check (total >= 0),
  observacoes text,
  vendedor_id uuid references auth.users(id),
  cancelado_em timestamptz,
  motivo_cancelamento text,
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now(),
  unique (loja_id, numero)
);

alter table pedidos enable row level security;
create trigger pedidos_atualizado_em before update on pedidos for each row execute function definir_atualizado_em();
create index pedidos_loja_id_idx on pedidos (loja_id);
create index pedidos_cliente_id_idx on pedidos (cliente_id);
create index pedidos_status_idx on pedidos (status);
create index pedidos_vendedor_id_idx on pedidos (vendedor_id);

create or replace function definir_numero_pedido()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  new.numero := proximo_numero_pedido(new.loja_id);
  return new;
end;
$$;

create trigger pedidos_definir_numero
before insert on pedidos
for each row execute function definir_numero_pedido();

-- pedido_itens: preco_unitario é sempre informado pela aplicação no momento
-- da criação (cópia do preço vigente da variação), nunca recalculado a
-- partir de variacoes/produtos depois de gravado.
create table pedido_itens (
  id uuid primary key default gen_random_uuid(),
  pedido_id uuid not null references pedidos(id) on delete cascade,
  variacao_id uuid not null references variacoes(id),
  quantidade integer not null check (quantidade > 0),
  preco_unitario numeric(10,2) not null check (preco_unitario >= 0),
  subtotal numeric(10,2) not null default 0 check (subtotal >= 0),
  criado_em timestamptz not null default now()
);

alter table pedido_itens enable row level security;
create index pedido_itens_pedido_id_idx on pedido_itens (pedido_id);
create index pedido_itens_variacao_id_idx on pedido_itens (variacao_id);

-- FK adiada de movimentacoes_estoque -> pedidos, criada agora que pedidos existe
alter table movimentacoes_estoque
  add constraint movimentacoes_estoque_pedido_id_fkey foreign key (pedido_id) references pedidos(id);

-- subtotal sempre calculado no banco: quantidade × preço unitário copiado
create or replace function calcular_subtotal_item()
returns trigger
language plpgsql
as $$
begin
  new.subtotal := new.quantidade * new.preco_unitario;
  return new;
end;
$$;

create trigger pedido_itens_calcular_subtotal
before insert or update on pedido_itens
for each row execute function calcular_subtotal_item();

-- total do pedido = soma dos subtotais - desconto + frete, sempre recalculado no banco
create or replace function recalcular_total_pedido(p_pedido_id uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  update pedidos
  set total = coalesce((select sum(subtotal) from pedido_itens where pedido_id = p_pedido_id), 0)
              - desconto + valor_frete
  where id = p_pedido_id;
end;
$$;

create or replace function recalcular_total_pedido_ao_mudar_itens()
returns trigger
language plpgsql
as $$
begin
  perform recalcular_total_pedido(coalesce(new.pedido_id, old.pedido_id));
  return coalesce(new, old);
end;
$$;

create trigger pedido_itens_recalcular_total
after insert or update or delete on pedido_itens
for each row execute function recalcular_total_pedido_ao_mudar_itens();

create or replace function recalcular_total_pedido_ao_mudar_desconto_frete()
returns trigger
language plpgsql
as $$
begin
  if new.desconto is distinct from old.desconto or new.valor_frete is distinct from old.valor_frete then
    perform recalcular_total_pedido(new.id);
  end if;
  return new;
end;
$$;

create trigger pedidos_recalcular_total_desconto_frete
after update on pedidos
for each row execute function recalcular_total_pedido_ao_mudar_desconto_frete();

-- políticas de pedidos: a permissão granular fina (editar/cancelar/dar_desconto)
-- é aplicada em trigger dedicado na migração seguinte; aqui só se garante o
-- isolamento por loja e a permissão mínima de ver/criar.
create policy pedidos_select on pedidos
for select
using (
  e_superadmin()
  or (loja_id = loja_do_usuario() and (tem_permissao('pedidos.ver_todos') or vendedor_id = auth.uid()))
);

create policy pedidos_insert on pedidos
for insert
with check (e_superadmin() or (loja_id = loja_do_usuario() and tem_permissao('pedidos.criar')));

create policy pedidos_update on pedidos
for update
using (e_superadmin() or loja_id = loja_do_usuario())
with check (e_superadmin() or loja_id = loja_do_usuario());

-- sem política de delete: pedidos nunca são apagados, só cancelados

create policy pedido_itens_select on pedido_itens
for select
using (
  e_superadmin()
  or exists (
    select 1 from pedidos p
    where p.id = pedido_itens.pedido_id
      and p.loja_id = loja_do_usuario()
      and (tem_permissao('pedidos.ver_todos') or p.vendedor_id = auth.uid())
  )
);

create policy pedido_itens_insert on pedido_itens
for insert
with check (
  e_superadmin()
  or exists (
    select 1 from pedidos p
    where p.id = pedido_itens.pedido_id
      and p.loja_id = loja_do_usuario()
      and tem_permissao('pedidos.criar')
  )
);

create policy pedido_itens_update on pedido_itens
for update
using (
  e_superadmin()
  or exists (select 1 from pedidos p where p.id = pedido_itens.pedido_id and p.loja_id = loja_do_usuario() and tem_permissao('pedidos.editar'))
)
with check (
  e_superadmin()
  or exists (select 1 from pedidos p where p.id = pedido_itens.pedido_id and p.loja_id = loja_do_usuario() and tem_permissao('pedidos.editar'))
);

create policy pedido_itens_delete on pedido_itens
for delete
using (
  e_superadmin()
  or exists (select 1 from pedidos p where p.id = pedido_itens.pedido_id and p.loja_id = loja_do_usuario() and tem_permissao('pedidos.editar'))
);
