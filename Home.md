# next-notion-cms Wiki

Welcome. This wiki documents **next-notion-cms**: a modern engineering documentation + portfolio + blog platform built with **Next.js (App Router)**, **Notion as a headless CMS**, and an optional authenticated dashboard powered by **Better Auth + Supabase (Postgres) + Drizzle**.

## What you can do with this template
- Publish content from Notion databases: **Blog, Articles, Tutorials, Projects, Wiki, Authors**
- Keep a local fallback content source (`content/`) for offline / failure modes
- Optional: auth + user dashboard + preference sync
- Optional: contact form integration via Telegram
- PWA assets are included (manifest + service worker)

## Start here
1. [Getting Started](Getting-Started)
2. [Notion CMS Setup](Notion-CMS-Setup)
3. (Optional) [Auth & Database Setup](Auth-and-Database-Setup)
4. 

## Core ideas (mental model)
- **Content source**: Notion is the primary CMS; local `content/` is the fallback.
- **Publishing control**: items show up when `Status = Published` (in Notion DB properties).
- **Caching/ISR**: the Notion fetch + page regeneration is optimized around ~1 hour intervals to reduce API usage and stay friendly to typical free-tier limits.