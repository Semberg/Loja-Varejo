# NexCom IA — instruções permanentes do projeto

Este arquivo é a fonte de verdade para todas as sessões futuras de trabalho neste repositório. Leia-o por completo antes de alterar qualquer código.

## O que é o NexCom IA

Plataforma **multiempresa (multi-tenant)** de vitrine digital e gestão para lojas e comércios do varejo brasileiro, vendida por assinatura a lojistas. Cada loja cliente tem:

1. **Vitrine pública**, acessível por `dominio.com.br/{slug-da-loja}`, desenhada primeiro para celular. O visitante navega sem cadastro, monta carrinho e finaliza o pedido pelo **WhatsApp da loja**, com mensagem pré-formatada (itens, variações, quantidades, total). **Não há pagamento online.**
2. **Área interna de gestão**: produtos, estoque, clientes, pedidos, relatórios, usuários e permissões.

Contas de loja são criadas **manualmente pela operação** após o fechamento da venda. **Não existe autocadastro nem período de teste** — não construir telas de assinatura, cobrança ou onboarding público.

## Fora do escopo (não implementar)

Login do comprador final, pagamento online, cálculo de frete por CEP, domínio próprio por loja, criação de papéis personalizados, nota fiscal, aplicativo móvel, API oficial do WhatsApp, cupons e fidelidade.

## Stack obrigatória

- React 19 + Vite + TypeScript + Tailwind CSS + React Router
- Supabase: Postgres, Auth, Storage e Row Level Security
- Hospedagem em Cloudflare Workers com static assets
- Repositório GitHub `Semberg/loja`
- Endereço público por caminho: `dominio.com.br/{slug-da-loja}`

## Perfis de usuário

| Perfil | Escopo | Papel |
|---|---|---|
| Superadministrador | toda a plataforma | equipe NexCom IA: cria lojas, suspende por inadimplência, dá suporte |
| Administrador da loja | uma loja | dono do comércio, acesso total aos dados da própria loja |
| Gerente | uma loja | opera o dia a dia, permissões editáveis |
| Vendedor | uma loja | registra pedidos e consulta produtos, permissões editáveis |
| Visitante | vitrine | anônimo, sem login |

### Modelo de permissões

Papéis fixos com permissões granulares editáveis por loja. O administrador marca/desmarca cada permissão de gerente e vendedor em tela dedicada.

Chaves: `produtos.ver`, `produtos.criar`, `produtos.editar`, `produtos.excluir`, `produtos.alterar_preco`, `estoque.ver`, `estoque.ajustar`, `pedidos.ver_todos`, `pedidos.criar`, `pedidos.editar`, `pedidos.cancelar`, `pedidos.dar_desconto`, `clientes.ver`, `clientes.gerenciar`, `relatorios.ver`, `relatorios.faturamento`, `usuarios.gerenciar`, `loja.configurar`, `permissoes.gerenciar`.

`usuarios.gerenciar`, `loja.configurar` e `permissoes.gerenciar` **nunca** podem ser concedidas a vendedor. O administrador tem todas de forma implícita e não editável.

## Modelo de dados

Toda tabela de domínio tem `loja_id` (chave de isolamento), `criado_em` e `atualizado_em`. Chaves primárias em UUID.

- **lojas**: nome, slug único, logotipo_url, cor_principal, whatsapp, endereco, horario_funcionamento, instagram, facebook, texto_apresentacao, situacao (ativa, suspensa, cancelada)
- **usuarios_loja**: user_id (auth.users), loja_id (nulo para superadmin), papel (superadmin, admin, gerente, vendedor), nome, ativo
- **permissoes_papel**: loja_id, papel, chave, concedida — único por (loja_id, papel, chave)
- **categorias**: loja_id, nome, ordem, ativo
- **produtos**: loja_id, categoria_id, nome, descricao, preco_base, ativo
- **produto_fotos**: produto_id, url, ordem — sem limite de quantidade de fotos
- **variacoes**: produto_id, nome, codigo_interno, preco (sobrepõe o preço base), estoque, estoque_minimo, ativo
- **movimentacoes_estoque**: loja_id, variacao_id, tipo (entrada, saida, ajuste, estorno), quantidade, saldo_apos, origem (manual, pedido), pedido_id, justificativa, usuario_id
- **clientes**: loja_id, nome, telefone, email, documento, endereco, observacoes
- **pedidos**: loja_id, numero sequencial por loja, cliente_id, status, forma_pagamento (dinheiro, pix, cartao_debito, cartao_credito, transferencia, outro), valor_frete, desconto, total, observacoes, vendedor_id, cancelado_em, motivo_cancelamento
- **pedido_itens**: pedido_id, variacao_id, quantidade, preco_unitario, subtotal
- **auditoria**: usuario_id, loja_id, acao, entidade, entidade_id, detalhes (jsonb)

## Regras de negócio inegociáveis

1. Estoque é controlado por **variação**, nunca por produto. Todo produto tem ao menos uma variação, criada automaticamente como "Padrão" quando não houver variações reais.
2. **Baixa automática de estoque** na transição `recebido` → `em_separacao`. Saldo insuficiente bloqueia a transição, indicando qual variação faltou.
3. **Cancelamento estorna o estoque**, gerando movimentação do tipo `estorno`.
4. Status do pedido: `recebido` → `em_separacao` → `aguardando_pagamento` → `a_caminho` ou `pronto_retirada` → `concluido`. `cancelado` disponível em qualquer etapa anterior à conclusão.
5. **Pedido concluído não pode ser editado nem cancelado.**
6. Total = soma dos subtotais − desconto + frete. Cálculo feito **no banco, por função**, não apenas na interface.
7. **Preço é copiado** para `pedido_itens` no momento do pedido, jamais referenciado — histórico não pode ser distorcido por alteração futura de preço.
8. **Estoque nunca fica negativo**, garantido por constraint no banco.
9. Numeração de pedidos **sequencial e independente por loja**, gerada no banco para evitar duplicidade em concorrência.
10. Produto sem variação ativa com saldo aparece na vitrine como **indisponível**, e não é removido do catálogo.
11. Alerta de estoque baixo quando `estoque <= estoque_minimo` e `estoque_minimo > 0`.
12. Loja suspensa tira a vitrine do ar e bloqueia o login, preservando todos os dados.

## Segurança (ponto mais crítico do projeto)

1. **RLS habilitada em todas as tabelas**, sem exceção, com políticas explícitas.
2. `loja_id` é a chave de isolamento. **O isolamento é garantido no banco**, nunca por filtro no frontend.
3. Funções auxiliares no Postgres: `loja_do_usuario()`, `papel_do_usuario()`, `e_superadmin()` e `tem_permissao(chave text)`. As políticas de RLS usam essas funções.
4. **Permissão escondida na interface não basta**: a operação também é bloqueada pela política de RLS.
5. A vitrine pública lê dados **somente por função `security definer`** que expõe campos selecionados de lojas ativas, produtos ativos e variações ativas. **É vedada política de leitura pública direta nas tabelas.**
6. A chave `service_role` **nunca** aparece no frontend, em variável `VITE_`, em arquivo versionado ou em log.
7. **Todo acesso do superadministrador a dados de uma loja gera registro na tabela de auditoria** (exigência LGPD).
8. Validação de dados no formulário **e** no banco, por constraint e check.

## Interface

- Idioma **português do Brasil** em todo o código, comentários, rótulos e mensagens de erro.
- Moeda BRL com `Intl.NumberFormat('pt-BR')`, datas em dd/mm/aaaa, fuso `America/Recife`.
- Paleta: `--tinta #16241D`, `--tinta-2 #5A6B62`, `--mata #14563F`, `--mata-claro #1F7A59`, `--etiqueta #F2B705`, `--papel #F5F6F2`, `--superficie #FFFFFF`, `--linha #DDE2DA`, `--alerta #B23A2E`, `--atencao #C77A0A`, `--sucesso #1F7A59`.
- Tipografia: **Bricolage Grotesque** (títulos), **Inter** (corpo), **JetBrains Mono** (todo dado numérico: preços, saldos, códigos, números de pedido). Valores monetários alinhados à direita nas tabelas.
- **Amarelo `--etiqueta` é exclusivo da ação principal**, uma por tela. Texto sobre amarelo é sempre `--tinta`.
- Elemento assinatura: preço na vitrine dentro de **etiqueta com canto chanfrado e furo**, nunca texto solto. Não usar etiqueta na área interna.
- A **cor principal da loja aplica-se somente à vitrine pública**, injetada como variável CSS em tempo de execução. A área interna mantém a identidade do NexCom IA.
- Escala de espaçamento: 4, 8, 12, 16, 24, 32, 48, 64. Raio: 6px em campos/botões, 10px em cartões, 0 em tabelas. Cartões usam borda, não sombra.
- Rótulo sempre visível acima do campo, nunca apenas placeholder. Mensagem de erro diz o que fazer ("Informe um telefone com DDD"), nunca "Campo inválido".
- Estados obrigatórios em toda tela: carregando (esqueleto), vazio (convite à ação), erro (o que houve e como resolver). Erros não pedem desculpas.
- No celular, tabelas viram lista de cartões. **Vitrine desenhada primeiro para celular**; área interna, primeiro para computador — mas pedidos e estoque precisam funcionar bem no celular.
- Vocabulário do lojista: produto, estoque, pedido, cliente, vendedor. Nunca registro, entidade ou transação. O verbo do botão se repete na confirmação: "Registrar pedido" produz "Pedido registrado".

## Convenções de código

- TypeScript estrito. **Proibido usar `any`.** Tipos do banco gerados por `supabase gen types`.
- Estrutura: `src/components`, `src/components/ui`, `src/pages/vitrine`, `src/pages/painel`, `src/hooks`, `src/lib`, `src/types`.
- Componentes em PascalCase, hooks em `useCamelCase.ts`.
- Nenhum componente acima de 300 linhas.
- **Nenhuma consulta ao Supabase dentro de componente de apresentação** — sempre em hook dedicado.
- Commits atômicos em português, padrão Conventional Commits. **Nunca executar `git push` sem que o usuário peça.**
- Não instalar dependências novas sem justificar a necessidade.

## Ordem de implementação

1. Estrutura base, roteamento e cliente Supabase
2. Migrações do banco com RLS e funções auxiliares
3. Autenticação e contexto de loja e permissões
4. Painel do superadministrador, para criar a primeira loja
5. Configuração da loja e identidade da vitrine
6. Categorias e produtos, com variações e fotos
7. Vitrine pública e carrinho
8. Clientes
9. Pedidos, com o ciclo de status
10. Estoque e movimentações
11. Usuários e matriz de permissões
12. Relatórios e exportação em CSV
13. Tratamento de erros, estados vazios e refinamento visual

**Relatórios da versão 1**: faturamento por período, pedidos por status, produtos mais vendidos, desempenho por vendedor, produtos com estoque abaixo do mínimo.

## Forma de trabalho

- Trabalhar **um item da ordem de implementação por vez**.
- Sempre apresentar o plano antes de alterar mais de um arquivo.
- Sempre rodar `npm run build` ao final de cada item.
- Se houver contradição ou lacuna nas instruções, **apontar antes de codificar** — não decidir sozinho.
