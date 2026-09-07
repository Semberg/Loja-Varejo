create table lojas (
  id uuid primary key default gen_random_uuid(),
  nome text not null check (char_length(trim(nome)) > 0),
  slug text not null unique check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  logotipo_url text,
  cor_principal text check (cor_principal ~ '^#[0-9a-fA-F]{6}$'),
  whatsapp text not null check (whatsapp ~ '^[0-9]{10,13}$'),
  endereco text,
  horario_funcionamento text,
  instagram text,
  facebook text,
  texto_apresentacao text,
  situacao situacao_loja not null default 'ativa',
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now()
);

alter table lojas enable row level security;

create trigger lojas_atualizado_em
before update on lojas
for each row execute function definir_atualizado_em();

create index lojas_slug_idx on lojas (slug);
create index lojas_situacao_idx on lojas (situacao);
