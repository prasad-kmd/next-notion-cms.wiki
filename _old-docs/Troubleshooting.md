# Troubleshooting

## Nothing shows up on /blog or /articles
Checklist:
- Is the Notion database shared with the integration?
- Is `NOTION_AUTH_TOKEN` correct?
- Are the DB IDs correct?
- Are items set to `Status = Published`?
- Are `Slug` values present and unique?

## I edited a Notion page but the site didn’t change
This is usually caching/ISR.
- Wait up to ~1 hour, or
- Trigger a redeploy in Vercel for immediate refresh.

## OAuth error: “redirect_uri mismatch”
Double-check callback URLs:
- Local: `http://localhost:3000/api/auth/callback/<provider>`
- Prod:  `https://your-domain.com/api/auth/callback/<provider>`

## Database connection errors
- Verify `DATABASE_URL`
- If using Supabase pooler, try the Transaction mode URI (port 6543)
- Run:
```bash
pnpm db:push
```

## Contact form not sending
- Verify `TELEGRAM_TOKEN` + `TELEGRAM_CHAT_ID`
- Confirm the bot is allowed to post to the chat/group