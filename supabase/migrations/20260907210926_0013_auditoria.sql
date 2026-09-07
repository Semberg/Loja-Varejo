create table auditoria (
  id uuid primary key default gen_random_uuid(),
  usuario_id uuid references auth.users(id),
  loja_id uuid references lojas(id) on delete set null,
  acao text not null,
  entidade text not null,
  entidade_id uuid,
  detalhes jsonb,
  criado_em timestamptz not null default now()
);

alter table auditoria enable row level security;
create index auditoria_loja_id_idx on auditoria (loja_id);
create index auditoria_usuario_id_idx on auditoria (usuario_id);

create policy auditoria_select on auditoria
for select
using (e_superadmin() or (loja_id = loja_do_usuario() and papel_do_usuario() = 'admin'));

-- chamada pelo painel do superadmin sempre que ele abre os dados de uma loja
-- específica; é a única forma de registrar leitura, já que o Postgres não
-- tem gatilho de SELECT
create or replace function registrar_acesso_loja(p_loja_id uuid, p_motivo text default null)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if not e_superadmin() then
    raise exception 'Somente o superadministrador pode registrar acesso de suporte a uma loja.';
  end if;

  insert into auditoria (usuario_id, loja_id, acao, entidade, entidade_id, detalhes)
  values (auth.uid(), p_loja_id, 'acesso_leitura', 'loja', p_loja_id, jsonb_build_object('motivo', p_motivo));
end;
$$;

-- registra automaticamente toda mutação feita pelo superadmin em tabelas de
-- domínio de uma loja (exigência de LGPD); mutações feitas pelo próprio
-- lojista não geram auditoria, só as do superadmin
create or replace function registrar_auditoria_mutacao()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_loja_id uuid;
  v_entidade_id uuid;
begin
  if not e_superadmin() then
    return coalesce(new, old);
  end if;

  v_entidade_id := coalesce(new.id, old.id);
  v_loja_id := coalesce(new.loja_id, old.loja_id);

  insert into auditoria (usuario_id, loja_id, acao, entidade, entidade_id, detalhes)
  values (
    auth.uid(),
    v_loja_id,
    lower(tg_op),
    tg_table_name,
    v_entidade_id,
    to_jsonb(coalesce(new, old))
  );

  return coalesce(new, old);
end;
$$;

create trigger auditoria_lojas after insert or update or delete on lojas for each row execute function registrar_auditoria_mutacao();
create trigger auditoria_produtos after insert or update or delete on produtos for each row execute function registrar_auditoria_mutacao();
create trigger auditoria_pedidos after insert or update or delete on pedidos for each row execute function registrar_auditoria_mutacao();
create trigger auditoria_clientes after insert or update or delete on clientes for each row execute function registrar_auditoria_mutacao();
create trigger auditoria_estoque after insert on movimentacoes_estoque for each row execute function registrar_auditoria_mutacao();
