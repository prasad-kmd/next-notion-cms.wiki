# Auth & Database Setup (Optional)

If you want login + a user dashboard + preferences sync, configure:
- Supabase (Postgres)
- Drizzle ORM
- Better Auth
- OAuth providers (Google, GitHub, etc.)

## 1) Supabase (Database)
1. Create a Supabase project
2. Get the connection string (Project Settings → Database)
3. Set:
   - `DATABASE_URL=postgresql://...`

Tip:
- If you use Supabase connection pooling (IPv4), use the Transaction mode URI (port 6543).

## 2) Better Auth
Generate a secret and set:
- `BETTER_AUTH_SECRET=...`
- `BETTER_AUTH_URL=http://localhost:3000` (dev) or your production URL

Generate secret examples:
```bash
npx auth secret
# or
openssl rand -base64 32
```

## 3) OAuth providers

### Google
- Set redirect URIs:
  - `http://localhost:3000/api/auth/callback/google`
  - `https://your-domain.com/api/auth/callback/google`
- Set:
  - `GOOGLE_CLIENT_ID`
  - `GOOGLE_CLIENT_SECRET`

### GitHub
- Callback:
  - `http://localhost:3000/api/auth/callback/github`
  - `https://your-domain.com/api/auth/callback/github`
- Set:
  - `GITHUB_CLIENT_ID`
  - `GITHUB_CLIENT_SECRET`

## 4) Run migrations (Drizzle)
Once `DATABASE_URL` is correct:
```bash
pnpm db:push
```

## How it works (behavior notes)
- Stateless JWT sessions (reduces DB lookups)
- On sign-in, local preferences/bookmarks can be merged into DB (`useAuthSync`)
- Account linking can happen automatically across providers with same email