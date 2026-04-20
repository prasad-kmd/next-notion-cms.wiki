# 🔑 OAuth Providers Setup

Extend authentication beyond email/password with social logins. Better Auth supports Google, GitHub, GitLab, Discord, and more. This guide covers configuration, security, and troubleshooting.

> ⏱️ **Setup time**: ~15 min per provider  
> 🔧 **Prerequisites**: Better Auth configured, `BETTER_AUTH_URL` set

---

## 📊 Supported Providers

| Provider | Client ID Source | Redirect URI Format | Notes |
|----------|-----------------|---------------------|-------|
| **Google** | Google Cloud Console | `http://localhost:3000/api/auth/callback/google` | Requires consent screen setup |
| **GitHub** | GitHub Developer Settings | `http://localhost:3000/api/auth/callback/github` | Enable `user:email` scope |
| **Discord** | Discord Developer Portal | `http://localhost:3000/api/auth/callback/discord` | Requires bot/app creation |
| **GitLab** | GitLab User Settings | `http://localhost:3000/api/auth/callback/gitlab` | Redirect URI exact match |

---

## 🔧 Step 1: Google OAuth Setup

1. Go to [console.cloud.google.com](https://console.cloud.google.com)
2. Create project → **OAuth consent screen** → External
3. Add scopes: `openid`, `email`, `profile`
4. **Credentials** → **Create OAuth Client ID** → Web application
5. Add Authorized Redirect URIs:
   - `http://localhost:3000/api/auth/callback/google`
   - `https://your-domain.com/api/auth/callback/google`
6. Copy **Client ID** & **Client Secret**

### Add to `.env.local`
```env
GOOGLE_CLIENT_ID="your-client-id.apps.googleusercontent.com"
GOOGLE_CLIENT_SECRET="your-client-secret"
```

---

## 🔧 Step 2: GitHub OAuth Setup

1. Go to [github.com/settings/developers](https://github.com/settings/developers)
2. **New OAuth App**
3. Homepage URL: `http://localhost:3000`
4. Authorization callback URL: `http://localhost:3000/api/auth/callback/github`
5. Copy **Client ID** → Generate new **Client Secret**

### Add to `.env.local`
```env
GITHUB_CLIENT_ID="your-client-id"
GITHUB_CLIENT_SECRET="your-client-secret"
```

---

## ⚙️ Step 3: Register Providers in Auth Config

```typescript
import { betterAuth } from "better-auth";
import { google, github } from "better-auth/plugins";

export const auth = betterAuth({
  // ... existing config
  plugins: [
    google({
      clientId: process.env.GOOGLE_CLIENT_ID!,
      clientSecret: process.env.GOOGLE_CLIENT_SECRET!,
    }),
    github({
      clientId: process.env.GITHUB_CLIENT_ID!,
      clientSecret: process.env.GITHUB_CLIENT_SECRET!,
    }),
  ],
});
```

---

## 🌐 Step 4: Test & Verify

1. Restart dev server
2. Visit `http://localhost:3000/auth/signin`
3. Click Google/GitHub button
4. Authorize in popup
5. Verify:
   - `account` table populated in Supabase
   - User redirected to `/dashboard`
   - Session cookie created

---

## 🛡️ Security & Best Practices

| Practice | Implementation |
|----------|---------------|
| **Exact redirect URIs** | No trailing slashes, match `BETTER_AUTH_URL` |
| **State & PKCE** | Better Auth handles automatically |
| **Scope minimization** | Request only `openid`, `email`, `profile` |
| **Secret rotation** | Update provider dashboard → env → restart |
| **Error handling** | Catch `OAuthError`, show user-friendly messages |

> ⚠️ **Never hardcode** client secrets. Use environment variables.

---

## 🚨 Troubleshooting OAuth

| Symptom | Cause | Fix |
|---------|-------|-----|
| `Redirect URI mismatch` | Typo or HTTP/HTTPS mismatch | Copy exact URI from provider, verify `BETTER_AUTH_URL` |
| `Missing email` | Provider didn't return email | Check scope, verify email is public/verified |
| `Account not linking` | Different email used | Ensure email matches existing `user` record |
| `401 after callback` | State/CSRF token expired | Check clock sync, reduce timeout if needed |
| `Google 403: Access blocked` | App not verified | Switch to "Testing" mode, add test users |

---

*➡️ Next: Store user settings with [[User Preferences Sync]]*