# 🔑 Adding New OAuth Providers

Better Auth supports a plugin-based OAuth system. This guide covers adding Discord, Microsoft, GitLab, Apple, and custom OIDC providers, configuring scopes, mapping user data, and securing callback flows.

> ⏱️ **Setup time**: ~15 min per provider  
> 🔧 **Prerequisites**: Better Auth configured, `BETTER_AUTH_URL` set

---

## 📊 Supported Providers Overview

| Provider | Plugin Name | Required Scopes | Callback Pattern |
|----------|-------------|-----------------|------------------|
| **Discord** | `discord()` | `identify`, `email` | `/api/auth/callback/discord` |
| **Microsoft** | `microsoft()` | `User.Read`, `email` | `/api/auth/callback/microsoft` |
| **GitLab** | `gitlab()` | `read_user`, `email` | `/api/auth/callback/gitlab` |
| **Apple** | `apple()` | `name`, `email` | `/api/auth/callback/apple` |
| **Custom OIDC** | `oauth2()` | Provider-specific | `/api/auth/callback/custom` |

---

## 🔧 Step 1: Discord OAuth Setup (Example)

### 1. Developer Portal Configuration
1. Go to [Discord Developer Portal](https://discord.com/developers/applications)
2. Create Application → **OAuth2** → **Add Redirect**
3. URL: `https://yourdomain.com/api/auth/callback/discord`
4. Copy `Client ID` & `Client Secret`

### 2. Environment Variables
```env
DISCORD_CLIENT_ID="your-discord-client-id"
DISCORD_CLIENT_SECRET="your-discord-client-secret"
```

### 3. Register Plugin
```typescript
// lib/auth.ts
import { discord } from "better-auth/plugins";

export const auth = betterAuth({
  // ... existing config
  plugins: [
    discord({
      clientId: process.env.DISCORD_CLIENT_ID!,
      clientSecret: process.env.DISCORD_CLIENT_SECRET!,
      scope: ["identify", "email"],
    }),
  ],
});
```

---

## 🔐 Step 2: Custom OIDC Provider

For enterprise SSO or providers not natively supported:

```typescript
import { oauth2 } from "better-auth/plugins";

export const auth = betterAuth({
  plugins: [
    oauth2({
      id: "custom-sso",
      name: "Custom SSO",
      issuer: "https://sso.company.com/.well-known/openid-configuration",
      clientId: process.env.SSO_CLIENT_ID!,
      clientSecret: process.env.SSO_CLIENT_SECRET!,
      authorizationEndpoint: "https://sso.company.com/authorize",
      tokenEndpoint: "https://sso.company.com/token",
      userInfoEndpoint: "https://sso.company.com/userinfo",
      scope: ["openid", "profile", "email"],
    }),
  ],
});
```

---

## 🔄 Step 3: User Data Mapping & Account Linking

Better Auth automatically maps standard OAuth fields. Customize with `profile` callback:

```typescript
discord({
  // ...
  profile: (profile) => ({
    id: profile.id,
    name: profile.global_name || profile.username,
    email: profile.email,
    image: profile.avatar 
      ? `https://cdn.discordapp.com/avatars/${profile.id}/${profile.avatar}.png`
      : null,
    emailVerified: true, // Discord verifies emails
  }),
})
```

### Account Linking Strategy
- First login → creates `user` + `account`
- Subsequent login with same email → links to existing `user`
- Different email → creates new `user` (configure `allowAccountLinking` if needed)

---

## 🛡️ Security & Best Practices

| Practice | Implementation |
|----------|---------------|
| **Exact redirect URIs** | Match `BETTER_AUTH_URL` exactly, no trailing slash |
| **PKCE by default** | Better Auth handles code challenge/verifier automatically |
| **State validation** | Prevents CSRF; never disable in production |
| **Scope minimization** | Request only what UI needs (`identify`, `email`) |
| **Secret rotation** | Update provider dashboard → Vercel env → redeploy |

---

## 🧪 Testing & Debugging

1. **Local Dev**: Use `ngrok http 3000` to expose callback URL for provider
2. **Provider Dashboard**: Add ngrok URL to allowed origins
3. **Verify Callback**: Check network tab for `302` redirect to `/api/auth/callback/*`
4. **Check DB**: Supabase `account` table should populate with provider details

---

## 🚨 Troubleshooting OAuth Providers

| Symptom | Cause | Fix |
|---------|-------|-----|
| `redirect_uri_mismatch` | Provider URL doesn't match `BETTER_AUTH_URL` | Copy exact callback URL from error, paste in provider dashboard |
| `Missing email` | Scope not requested or user has private email | Add `email` scope, prompt user to make email public |
| `Invalid state` | Clock skew or cookie blocking | Sync server time, disable third-party cookie blocking for dev |
| `Account not linking` | Different email used on first login | Clear cookies, register with matching email, or implement manual linking flow |
| `Apple ID token error` | Missing `form_post` response mode | Add `responseType: "code id_token"` in config |

> ❓ **Still stuck?** Enable debug logs: `DEBUG=better-auth:*` and check Vercel deployment logs.

---

*➡️ Next: Build specialized UI components in [[Custom Block Renderers]]*