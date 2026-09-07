create table usuarios_loja (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  loja_id uuid references lojas(id) on delete cascade,
  papel papel_usuario not null,
  nome text not null check (char_length(trim(nome)) > 0),
  ativo boolean not null default true,
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now(),
  constraint usuarios_loja_papel_loja_check check (
    (papel = 'superadmin' and loja_id is null) or
    (papel <> 'superadmin' and loja_id is not null)
  ),
  unique (user_id, loja_id)
);

alter table usuarios_loja enable row level security;

create trigger usuarios_loja_atualizado_em
before update on usuarios_loja
for each row execute function definir_atualizado_em();

create index usuarios_loja_loja_id_idx on usuarios_loja (loja_id);
create index usuarios_loja_user_id_idx on usuarios_loja (user_id);

-- garante um único registro de superadmin por usuário (loja_id nulo não é coberto pelo unique acima)
create unique index usuarios_loja_superadmin_unico on usuarios_loja (user_id) where papel = 'superadmin';
