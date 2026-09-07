-- Única porta de leitura pública: expõe somente campos selecionados de loja
-- ativa, produtos ativos e variações ativas. Nenhuma política de SELECT
-- pública é criada em nenhuma tabela de domínio.
create or replace function obter_vitrine(p_slug text)
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_loja record;
  v_resultado jsonb;
begin
  select id, nome, slug, logotipo_url, cor_principal, whatsapp, endereco,
         horario_funcionamento, instagram, facebook, texto_apresentacao
  into v_loja
  from lojas
  where slug = p_slug and situacao = 'ativa';

  if v_loja.id is null then
    return null;
  end if;

  select jsonb_build_object(
    'loja', to_jsonb(v_loja),
    'categorias', (
      select coalesce(jsonb_agg(jsonb_build_object('id', c.id, 'nome', c.nome, 'ordem', c.ordem) order by c.ordem), '[]'::jsonb)
      from categorias c
      where c.loja_id = v_loja.id and c.ativo
    ),
    'produtos', (
      select coalesce(jsonb_agg(jsonb_build_object(
        'id', p.id,
        'categoria_id', p.categoria_id,
        'nome', p.nome,
        'descricao', p.descricao,
        'preco_base', p.preco_base,
        'fotos', (
          select coalesce(jsonb_agg(jsonb_build_object('url', f.url, 'ordem', f.ordem) order by f.ordem), '[]'::jsonb)
          from produto_fotos f where f.produto_id = p.id
        ),
        'variacoes', (
          select coalesce(jsonb_agg(jsonb_build_object(
            'id', v.id, 'nome', v.nome, 'preco', v.preco, 'disponivel', v.estoque > 0
          ) order by v.nome), '[]'::jsonb)
          from variacoes v where v.produto_id = p.id and v.ativo
        )
      )), '[]'::jsonb)
      from produtos p
      where p.loja_id = v_loja.id and p.ativo
    )
  ) into v_resultado;

  return v_resultado;
end;
$$;

grant execute on function obter_vitrine(text) to anon, authenticated;
