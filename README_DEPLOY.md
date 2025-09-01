
# EstoqueLite – Deploy Pack
Gerado em 2025-09-01 01:37:01

Arquivos incluídos:
- `schema_postgres.sql` – Estrutura do banco (Postgres).
- `.env.backend.example` – Variáveis do backend.
- `.env.frontend.example` – Variáveis do frontend.
- `cors_example.ts` – Trecho de CORS para Express.
- `stripe_webhook.txt` – Passos do webhook Stripe.

## Passo a passo (resumo)
1. Crie um Postgres (Supabase/Neon/Railway) e execute `schema_postgres.sql`.
2. Suba o backend (Render/Railway/Fly.io). Configure as envs de `.env.backend.example`.
3. Suba o frontend (Vercel/Netlify). Configure `VITE_API_BASE_URL` para o endereço do backend.
4. (Opcional) Configure SMTP para recuperação de senha e alertas.
5. (Opcional) Configure Cloudinary para upload de imagens.
6. (Opcional) Configure Stripe e o webhook (veja `stripe_webhook.txt`).

## Testes rápidos (curl)
- Saúde do backend: `curl https://API_BACKEND/health`
- Login (POST): `curl -X POST https://API_BACKEND/auth/login -H "Content-Type: application/json" -d '{"email":"demo@demo.com","password":"..."}'`

Boa publicação!
