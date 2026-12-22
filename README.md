# LUXORA MARKET

Aplicação web estática com frontend responsivo, Supabase Auth e PostgreSQL/RLS.

## Estrutura
- `index.html` — página inicial e identidade visual.
- `assets/css/styles.css` — estilos existentes.
- `assets/js/app.js` — navegação e utilitários de interface.
- `assets/js/supabase.js` — autenticação.
- `assets/js/backend.js` — operações Supabase das páginas.
- `pages/` — autenticação, painel, catálogo, pedidos, recompensas, equipa e administração.

## Backend
Projeto Supabase: `oncizateigwaqbmjejdl` (LUXORA MARKET).
As tabelas públicas com dados privados têm RLS ativado. Operações de saldo e revisão são executadas por funções PostgreSQL com verificação de sessão e de função administrativa. A chave publishable é usada no browser; nenhuma service-role key é incluída no frontend.

## Configuração pendente no painel Supabase
Em Authentication → URL Configuration:
- Site URL: domínio de produção da LUXORA.
- Redirect URLs: domínio de produção e `/pages/**` para confirmação e recuperação de conta.
Confirme também o método Email e a política de confirmação.

## Limites operacionais
Não existe gateway bancário ou carteira móvel ligado. Um comprovativo não confirma um pagamento; a revisão administrativa deve ser confrontada com o extrato do prestador. Pedidos de depósito aprovados apenas registam a verificação e não creditam automaticamente saldo. Levantamentos permanecem sujeitos a fundos legítimos, reserva transacional e confirmação externa do pagamento. O catálogo não constitui produto de investimento, não calcula juros nem promete rendimentos. Atividade financeira só deve ser ativada após autorização legal e integração com prestadores autorizados.

## Publicação
O repositório `Moises204/luxora-market` está ligado ao projeto Vercel existente `luxora-market`; commits na branch `main` acionam a publicação.
