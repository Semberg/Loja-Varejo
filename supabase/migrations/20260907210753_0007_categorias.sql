create table categorias (
  id uuid primary key default gen_random_uuid(),
  loja_id uuid not null references lojas(id) on delete cascade,
  nome text not null check (char_length(trim(nome)) > 0),
  ordem integer not null default 0,
  ativo boolean not null default true,
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now(),
  unique (loja_id, nome)
);

alter table categorias enable row level security;

create trigger categorias_atualizado_em
before update on categorias
for each row execute function definir_atualizado_em();

create index categorias_loja_id_idx on categorias (loja_id);

create policy categorias_select on categorias
for select
using (e_superadmin() or loja_id = loja_do_usuario());

create policy categorias_insert on categorias
for insert
with check (e_superadmin() or (loja_id = loja_do_usuario() and tem_permissao('produtos.criar')));

create policy categorias_update on categorias
for update
using (e_superadmin() or (loja_id = loja_do_usuario() and tem_permissao('produtos.editar')))
with check (e_superadmin() or (loja_id = loja_do_usuario() and tem_permissao('produtos.editar')));

create policy categorias_delete on categorias
for delete
using (e_superadmin() or (loja_id = loja_do_usuario() and tem_permissao('produtos.excluir')));
