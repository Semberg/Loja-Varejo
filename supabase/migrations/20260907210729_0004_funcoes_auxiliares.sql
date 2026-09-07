-- Funções auxiliares usadas pelas políticas de RLS em todo o banco.

create or replace function loja_do_usuario()
returns uuid
language sql
stable
security definer
set search_path = public
as $$
  select loja_id from usuarios_loja where user_id = auth.uid() and ativo limit 1;
$$;

create or replace function papel_do_usuario()
returns papel_usuario
language sql
stable
security definer
set search_path = public
as $$
  select papel from usuarios_loja where user_id = auth.uid() and ativo limit 1;
$$;

create or replace function e_superadmin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from usuarios_loja
    where user_id = auth.uid() and papel = 'superadmin' and ativo
  );
$$;

-- linguagem plpgsql: a resolução de permissoes_papel só acontece em tempo de
-- execução, então esta função pode ser criada antes da tabela existir.
create or replace function tem_permissao(chave chave_permissao)
returns boolean
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  papel_atual papel_usuario;
  loja_atual uuid;
  resultado boolean;
begin
  if e_superadmin() then
    return true;
  end if;

  papel_atual := papel_do_usuario();
  loja_atual := loja_do_usuario();

  if papel_atual = 'admin' then
    return true;
  end if;

  if papel_atual is null or loja_atual is null then
    return false;
  end if;

  select concedida into resultado
  from permissoes_papel
  where loja_id = loja_atual
    and papel = papel_atual
    and permissoes_papel.chave = tem_permissao.chave;

  return coalesce(resultado, false);
end;
$$;
