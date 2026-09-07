create policy lojas_select on lojas
for select
using (e_superadmin() or id = loja_do_usuario());

create policy lojas_update on lojas
for update
using (e_superadmin() or (id = loja_do_usuario() and tem_permissao('loja.configurar')))
with check (e_superadmin() or (id = loja_do_usuario() and tem_permissao('loja.configurar')));

create policy lojas_insert on lojas
for insert
with check (e_superadmin());

create policy lojas_delete on lojas
for delete
using (e_superadmin());

create policy usuarios_loja_select on usuarios_loja
for select
using (
  e_superadmin()
  or user_id = auth.uid()
  or (loja_id = loja_do_usuario() and tem_permissao('usuarios.gerenciar'))
);

create policy usuarios_loja_insert on usuarios_loja
for insert
with check (e_superadmin() or (loja_id = loja_do_usuario() and tem_permissao('usuarios.gerenciar')));

create policy usuarios_loja_update on usuarios_loja
for update
using (e_superadmin() or (loja_id = loja_do_usuario() and tem_permissao('usuarios.gerenciar')))
with check (e_superadmin() or (loja_id = loja_do_usuario() and tem_permissao('usuarios.gerenciar')));

create policy usuarios_loja_delete on usuarios_loja
for delete
using (e_superadmin() or (loja_id = loja_do_usuario() and tem_permissao('usuarios.gerenciar')));
