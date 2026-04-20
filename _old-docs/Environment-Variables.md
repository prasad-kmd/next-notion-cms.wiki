# Environment Variables

You can copy `.env.local.example` → `.env.local` and fill values.

## Required (Notion CMS)
| Variable | Required | Notes |
|---|---:|---|
| NOTION_AUTH_TOKEN | Yes | Internal Integration Token |
| NOTION_BLOG_ID | Yes | Notion database ID |
| NOTION_ARTICLES_ID | Yes | Notion database ID |
| NOTION_TUTORIALS_ID | Yes | Notion database ID |
| NOTION_PROJECTS_ID | Yes | Notion database ID |
| NOTION_WIKI_ID | Yes | Notion database ID |
| NOTION_AUTHORS_ID | Yes | Notion database ID |

## Optional (GitHub API)
| Variable | Required | Notes |
|---|---:|---|
| NEXT_PUBLIC_GITHUB_TOKEN | No | Raises GitHub API rate limit |
| NEXT_PUBLIC_GITHUB_USERNAME | No | Used for profile/repo widgets |
| NEXT_PUBLIC_GITHUB_URL | No | Social link |

## Optional (Telegram contact form)
| Variable | Required | Notes |
|---|---:|---|
| TELEGRAM_TOKEN | No | Telegram bot token |
| TELEGRAM_CHAT_ID | No | Chat/group ID |

## Optional (Auth + DB)
| Variable | Required | Notes |
|---|---:|---|
| DATABASE_URL | If using auth/dashboard | Supabase Postgres URL |
| BETTER_AUTH_SECRET | If using auth | Secret string |
| BETTER_AUTH_URL | If using auth | Base URL for callbacks |

## Optional (OAuth)
| Variable | Required | Notes |
|---|---:|---|
| GOOGLE_CLIENT_ID / SECRET | No | Google OAuth |
| GITHUB_CLIENT_ID / SECRET | No | GitHub OAuth |

## Optional (Site + misc)
| Variable | Required | Notes |
|---|---:|---|
| SITE_URL | Recommended in prod | Public production URL |
| NEXT_PUBLIC_EMAIL | No | Public contact email |
| NEXT_PUBLIC_VAPID_PUBLIC_KEY | No | Web push / VAPID |
| NEXT_TELEMETRY_DISABLED=1 | No | Disables Next telemetry |