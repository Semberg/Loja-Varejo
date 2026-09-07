create table permissoes_papel (
  id uuid primary key default gen_random_uuid(),
  loja_id uuid not null references lojas(id) on delete cascade,
  papel papel_usuario not null check (papel in ('gerente', 'vendedor')),
  chave chave_permissao not null,
  concedida boolean not null default false,
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now(),
  unique (loja_id, papel, chave),
  constraint permissoes_papel_vendedor_restrita check (
    not (papel = 'vendedor' and chave in ('usuarios.gerenciar', 'loja.configurar', 'permissoes.gerenciar') and concedida)
  )
);

alter table permissoes_papel enable row level security;

create trigger permissoes_papel_atualizado_em
before update on permissoes_papel
for each row execute function definir_atualizado_em();

create index permissoes_papel_loja_id_idx on permissoes_papel (loja_id);

-- popula automaticamente todas as chaves x papel (gerente, vendedor) quando uma loja é criada,
-- para que a tela de permissões só precise ligar/desligar linhas já existentes
create or replace function popular_permissoes_padrao()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  papel_alvo papel_usuario;
  chave_atual chave_permissao;
begin
  foreach papel_alvo in array array['gerente', 'vendedor']::papel_usuario[]
  loop
    foreach chave_atual in array enum_range(null::chave_permissao)
    loop
      insert into permissoes_papel (loja_id, papel, chave, concedida)
      values (new.id, papel_alvo, chave_atual, false)
      on conflict (loja_id, papel, chave) do nothing;
    end loop;
  end loop;
  return new;
end;
$$;

create trigger lojas_popular_permissoes
after insert on lojas
for each row execute function popular_permissoes_padrao();

create policy permissoes_papel_select on permissoes_papel
for select
using (e_superadmin() or loja_id = loja_do_usuario());

create policy permissoes_papel_insert on permissoes_papel
for insert
with check (e_superadmin());

create policy permissoes_papel_update on permissoes_papel
for update
using (e_superadmin() or (loja_id = loja_do_usuario() and tem_permissao('permissoes.gerenciar')))
with check (e_superadmin() or (loja_id = loja_do_usuario() and tem_permissao('permissoes.gerenciar')));

create policy permissoes_papel_delete on permissoes_papel
for delete
using (e_superadmin());
