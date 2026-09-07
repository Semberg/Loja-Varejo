create table produtos (
  id uuid primary key default gen_random_uuid(),
  loja_id uuid not null references lojas(id) on delete cascade,
  categoria_id uuid references categorias(id) on delete set null,
  nome text not null check (char_length(trim(nome)) > 0),
  descricao text,
  preco_base numeric(10,2) not null check (preco_base >= 0),
  ativo boolean not null default true,
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now()
);

alter table produtos enable row level security;
create trigger produtos_atualizado_em before update on produtos for each row execute function definir_atualizado_em();
create index produtos_loja_id_idx on produtos (loja_id);
create index produtos_categoria_id_idx on produtos (categoria_id);

create table variacoes (
  id uuid primary key default gen_random_uuid(),
  produto_id uuid not null references produtos(id) on delete cascade,
  nome text not null check (char_length(trim(nome)) > 0),
  codigo_interno text,
  preco numeric(10,2) check (preco >= 0),
  estoque integer not null default 0 check (estoque >= 0),
  estoque_minimo integer not null default 0 check (estoque_minimo >= 0),
  ativo boolean not null default true,
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now(),
  unique (produto_id, nome)
);

alter table variacoes enable row level security;
create trigger variacoes_atualizado_em before update on variacoes for each row execute function definir_atualizado_em();
create index variacoes_produto_id_idx on variacoes (produto_id);

create table produto_fotos (
  id uuid primary key default gen_random_uuid(),
  produto_id uuid not null references produtos(id) on delete cascade,
  url text not null,
  ordem integer not null default 0,
  criado_em timestamptz not null default now()
);

alter table produto_fotos enable row level security;
create index produto_fotos_produto_id_idx on produto_fotos (produto_id);

-- cria a variação "Padrão" automaticamente quando um produto é cadastrado
create or replace function criar_variacao_padrao()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into variacoes (produto_id, nome, preco, estoque, estoque_minimo, ativo)
  values (new.id, 'Padrão', null, 0, 0, true);
  return new;
end;
$$;

create trigger produtos_criar_variacao_padrao
after insert on produtos
for each row execute function criar_variacao_padrao();

-- alterar preço exige a permissão específica produtos.alterar_preco,
-- separada da permissão geral produtos.editar
create or replace function impedir_alteracao_preco_produto()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if not e_superadmin() and new.preco_base is distinct from old.preco_base and not tem_permissao('produtos.alterar_preco') then
    raise exception 'Você não tem permissão para alterar o preço deste produto.';
  end if;
  return new;
end;
$$;

create trigger produtos_checar_alteracao_preco
before update on produtos
for each row execute function impedir_alteracao_preco_produto();

create or replace function impedir_alteracao_preco_variacao()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if not e_superadmin() and new.preco is distinct from old.preco and not tem_permissao('produtos.alterar_preco') then
    raise exception 'Você não tem permissão para alterar o preço desta variação.';
  end if;
  return new;
end;
$$;

create trigger variacoes_checar_alteracao_preco
before update on variacoes
for each row execute function impedir_alteracao_preco_variacao();

-- políticas de produtos
create policy produtos_select on produtos for select using (e_superadmin() or loja_id = loja_do_usuario());
create policy produtos_insert on produtos for insert with check (e_superadmin() or (loja_id = loja_do_usuario() and tem_permissao('produtos.criar')));
create policy produtos_update on produtos for update
  using (e_superadmin() or (loja_id = loja_do_usuario() and tem_permissao('produtos.editar')))
  with check (e_superadmin() or (loja_id = loja_do_usuario() and tem_permissao('produtos.editar')));
create policy produtos_delete on produtos for delete using (e_superadmin() or (loja_id = loja_do_usuario() and tem_permissao('produtos.excluir')));

-- políticas de variações (acesso via join com produtos, pois não têm loja_id direto)
create policy variacoes_select on variacoes for select using (
  e_superadmin() or exists (select 1 from produtos p where p.id = variacoes.produto_id and p.loja_id = loja_do_usuario())
);
create policy variacoes_insert on variacoes for insert with check (
  e_superadmin() or exists (select 1 from produtos p where p.id = variacoes.produto_id and p.loja_id = loja_do_usuario() and tem_permissao('produtos.criar'))
);
create policy variacoes_update on variacoes for update
  using (e_superadmin() or exists (select 1 from produtos p where p.id = variacoes.produto_id and p.loja_id = loja_do_usuario() and tem_permissao('produtos.editar')))
  with check (e_superadmin() or exists (select 1 from produtos p where p.id = variacoes.produto_id and p.loja_id = loja_do_usuario() and tem_permissao('produtos.editar')));
create policy variacoes_delete on variacoes for delete using (
  e_superadmin() or exists (select 1 from produtos p where p.id = variacoes.produto_id and p.loja_id = loja_do_usuario() and tem_permissao('produtos.excluir'))
);

-- políticas de fotos (mesmo padrão de variações)
create policy produto_fotos_select on produto_fotos for select using (
  e_superadmin() or exists (select 1 from produtos p where p.id = produto_fotos.produto_id and p.loja_id = loja_do_usuario())
);
create policy produto_fotos_insert on produto_fotos for insert with check (
  e_superadmin() or exists (select 1 from produtos p where p.id = produto_fotos.produto_id and p.loja_id = loja_do_usuario() and tem_permissao('produtos.editar'))
);
create policy produto_fotos_update on produto_fotos for update
  using (e_superadmin() or exists (select 1 from produtos p where p.id = produto_fotos.produto_id and p.loja_id = loja_do_usuario() and tem_permissao('produtos.editar')))
  with check (e_superadmin() or exists (select 1 from produtos p where p.id = produto_fotos.produto_id and p.loja_id = loja_do_usuario() and tem_permissao('produtos.editar')));
create policy produto_fotos_delete on produto_fotos for delete using (
  e_superadmin() or exists (select 1 from produtos p where p.id = produto_fotos.produto_id and p.loja_id = loja_do_usuario() and tem_permissao('produtos.editar'))
);
