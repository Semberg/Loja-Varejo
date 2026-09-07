create table clientes (
  id uuid primary key default gen_random_uuid(),
  loja_id uuid not null references lojas(id) on delete cascade,
  nome text not null check (char_length(trim(nome)) > 0),
  telefone text not null check (telefone ~ '^[0-9]{10,13}$'),
  email text,
  documento text,
  endereco text,
  observacoes text,
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now()
);

alter table clientes enable row level security;
create trigger clientes_atualizado_em before update on clientes for each row execute function definir_atualizado_em();
create index clientes_loja_id_idx on clientes (loja_id);

create policy clientes_select on clientes for select using (e_superadmin() or (loja_id = loja_do_usuario() and tem_permissao('clientes.ver')));
create policy clientes_insert on clientes for insert with check (e_superadmin() or (loja_id = loja_do_usuario() and tem_permissao('clientes.gerenciar')));
create policy clientes_update on clientes for update
  using (e_superadmin() or (loja_id = loja_do_usuario() and tem_permissao('clientes.gerenciar')))
  with check (e_superadmin() or (loja_id = loja_do_usuario() and tem_permissao('clientes.gerenciar')));
create policy clientes_delete on clientes for delete using (e_superadmin() or (loja_id = loja_do_usuario() and tem_permissao('clientes.gerenciar')));
