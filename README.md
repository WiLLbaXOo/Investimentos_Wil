# Investimentos Wil

## Configuração do Supabase
1. Abra o projeto Supabase > SQL Editor > New query.
2. Execute todo o arquivo `supabase/setup.sql`.
3. Cada pessoa deve criar conta na página e confirmar o e-mail.
4. Para liberar acesso, execute o INSERT comentado no final do SQL com os e-mails exatos dos usuários autorizados.

## Publicação no GitHub Pages
1. Abra Settings > Pages.
2. Em Build and deployment, selecione GitHub Actions.
3. O workflow deste repositório fará a publicação automaticamente após o commit.
4. O endereço será https://willbaxoo.github.io/Investimentos_Wil/

Em Supabase > Authentication > URL Configuration, adicione o endereço publicado em Site URL e Redirect URLs.

## Segurança
O HTML usa uma chave publishable, que é uma chave pública de cliente. A segurança dos dados depende das políticas RLS e da lista de e-mails autorizados. Nunca adicione a chave service_role ou qualquer chave secreta ao HTML.
