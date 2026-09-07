create extension if not exists pgcrypto;

create type papel_usuario as enum ('superadmin', 'admin', 'gerente', 'vendedor');
create type situacao_loja as enum ('ativa', 'suspensa', 'cancelada');
create type tipo_movimentacao_estoque as enum ('entrada', 'saida', 'ajuste', 'estorno');
create type origem_movimentacao_estoque as enum ('manual', 'pedido');
create type status_pedido as enum ('recebido', 'em_separacao', 'aguardando_pagamento', 'a_caminho', 'pronto_retirada', 'concluido', 'cancelado');
create type forma_pagamento as enum ('dinheiro', 'pix', 'cartao_debito', 'cartao_credito', 'transferencia', 'outro');
create type chave_permissao as enum (
  'produtos.ver', 'produtos.criar', 'produtos.editar', 'produtos.excluir', 'produtos.alterar_preco',
  'estoque.ver', 'estoque.ajustar',
  'pedidos.ver_todos', 'pedidos.criar', 'pedidos.editar', 'pedidos.cancelar', 'pedidos.dar_desconto',
  'clientes.ver', 'clientes.gerenciar',
  'relatorios.ver', 'relatorios.faturamento',
  'usuarios.gerenciar', 'loja.configurar', 'permissoes.gerenciar'
);

-- função genérica reutilizada por toda tabela de domínio com coluna atualizado_em
create or replace function definir_atualizado_em()
returns trigger
language plpgsql
as $$
begin
  new.atualizado_em = now();
  return new;
end;
$$;
