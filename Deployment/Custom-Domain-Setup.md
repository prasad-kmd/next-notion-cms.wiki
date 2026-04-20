# 🌍 Custom Domain Setup

Replace the default `*.vercel.app` URL with your branded domain (e.g., `docs.yourcompany.com`). Vercel handles SSL/TLS automatically and provides global DNS management.

> ⏱️ **Setup time**: ~15 minutes  
> 🌐 **DNS propagation**: 5 minutes to 48 hours (usually < 30 min)

---

## 📐 Domain Architecture

```mermaid
graph LR
    A[User] --> B[DNS Provider]
    B --> C[Vercel DNS/Proxy]
    C --> D[Vercel Edge Network]
    D --> E[Next.js App]
    E --> F[Notion/Supabase APIs]
```

---

## 📝 Step 1: Choose Domain Type

| Type | Example | Use Case | DNS Record |
|------|---------|----------|------------|
| **Apex** | `yourdomain.com` | Main site | `A` or `ALIAS` |
| **Subdomain** | `docs.yourdomain.com` | Documentation/blog | `CNAME` |
| **www** | `www.yourdomain.com` | Redirect to apex | `CNAME` |

> 💡 **Best Practice**: Use `www` as primary, redirect apex to `www` (or vice versa). Pick one canonical URL for SEO.

---

## 🔧 Step 2: Add Domain in Vercel

1. Go to Project → **Settings** → **Domains**
2. Enter your domain (e.g., `docs.yourdomain.com`)
3. Click **Add**
4. Vercel displays verification status & DNS records

---

## 🌐 Step 3: Configure DNS Records

Update your DNS provider (Cloudflare, GoDaddy, Namecheap, etc.):

### For Subdomain (`docs.yourdomain.com`)
| Type | Name | Value | TTL |
|------|------|-------|-----|
| `CNAME` | `docs` | `cname.vercel-dns.com` | Auto |

### For Apex (`yourdomain.com`)
| Type | Name | Value | TTL |
|------|------|-------|-----|
| `A` | `@` | `76.76.21.21` | Auto |
| `A` | `@` | `76.76.21.121` | Auto |
| `AAAA` | `@` | `2606:4700::6810:1515` | Auto |
| `AAAA` | `@` | `2606:4700::6810:1615` | Auto |

> ⚠️ **Cloudflare users**: Set proxy to **DNS only** (gray cloud) during setup, or enable Vercel integration. Vercel handles SSL.

---

## 🔒 Step 4: SSL & HTTPS Verification

Vercel automatically provisions Let's Encrypt certificates:
1. DNS verified → Status changes to **Valid**
2. SSL certificate issued (~2-5 mins)
3. `https://` enforced automatically
4. HSTS header added for security

> ✅ **Check**: `curl -I https://yourdomain.com` → `HTTP/2 200`, `strict-transport-security` present

---

## 🔄 Step 5: www Redirect Configuration

If you use apex as primary, redirect `www`:
1. Add `www.yourdomain.com` in Vercel Domains
2. Vercel auto-detects redirect relationship
3. Set **Redirect** to your primary domain

Or add to `next.config.ts`:
```typescript
async redirects() {
  return [
    { source: '/www/:path*', destination: '/:path*', permanent: true }
  ];
}
```

---

## 🚨 Troubleshooting Domain Issues

| Symptom | Cause | Fix |
|---------|-------|-----|
| `Pending` status > 30 min | DNS not propagated or record mismatch | Verify record type/value, flush DNS cache |
| `SSL certificate error` | Proxy interfering or invalid record | Disable Cloudflare proxy temporarily |
| `Mixed content warnings` | Hardcoded `http://` in code | Replace with `https://` or relative paths |
| `Apex domain 502` | Missing A/AAAA records | Add all 4 Vercel IPs |
| `Redirect loop` | Conflicting `next.config` + Vercel settings | Remove duplicate redirects, keep one source |

> 💡 **Pro tip**: Use `dig yourdomain.com` or `nslookup` to verify DNS resolution before waiting for propagation.

---

*➡️ Next: Understand content updates in [[ISR & Caching Strategy]]*