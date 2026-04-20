# Deployment (Vercel recommended)

## 1) Create a Vercel project
- Import the GitHub repo in Vercel

## 2) Set environment variables
In Vercel → Settings → Environment Variables, add:
- All required Notion variables (see [[Environment Variables|Environment-Variables]])
- Optional: Auth/DB vars, OAuth vars, Telegram vars

## 3) Deploy
Trigger a deployment.

## Important: update timing (cache/ISR)
This app uses caching + ISR (roughly hourly) to stay within typical free-tier limits.
That means:
- Updates in Notion may take ~1 hour to show on the live site (depending on revalidation)
- New pages can appear on first visit, but list pages may lag until cache expires

If you need immediate updates:
- Trigger a manual redeploy in Vercel.

## Security notes
- Keep secrets server-side (Notion token, Telegram token, DB URLs).
- Only use NEXT_PUBLIC_* for values you’re okay exposing to browsers.