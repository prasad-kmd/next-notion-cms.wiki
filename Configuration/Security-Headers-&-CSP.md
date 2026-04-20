# 🛡️ Security Headers & CSP

Proper HTTP headers and Content Security Policy (CSP) protect against XSS, clickjacking, MIME sniffing, and unauthorized resource loading. This guide provides production-ready headers tailored for `next-notion-cms`.

> ⏱️ **Setup time**: ~15 minutes  
> 🔒 **Impact**: Improves security score (A+ on securityheaders.com)

---

## 📐 Implementation in Next.js

Add to `next.config.ts`:

```typescript
import type { NextConfig } from "next";

const securityHeaders = [
  { key: "X-DNS-Prefetch-Control", value: "on" },
  { key: "Strict-Transport-Security", value: "max-age=63072000; includeSubDomains; preload" },
  { key: "X-Content-Type-Options", value: "nosniff" },
  { key: "X-Frame-Options", value: "SAMEORIGIN" },
  { key: "Permissions-Policy", value: "camera=(), microphone=(), geolocation=()" },
  { key: "Referrer-Policy", value: "strict-origin-when-cross-origin" },
  {
    key: "Content-Security-Policy",
    value: csp,
  },
];

export default {
  async headers() {
    return [{ source: "/:path*", headers: securityHeaders }];
  },
} as NextConfig;
```

---

## 🔒 Content Security Policy (CSP) Breakdown

```typescript
const csp = [
  "default-src 'self'",
  "script-src 'self' 'unsafe-inline' 'unsafe-eval' https://www.googletagmanager.com",
  "style-src 'self' 'unsafe-inline' https://fonts.googleapis.com https://cdn.jsdelivr.net",
  "img-src 'self' data: https://www.notion.so https://notion.so https://images.unsplash.com",
  "font-src 'self' https://fonts.gstatic.com",
  "connect-src 'self' https://api.notion.com https://*.supabase.co",
  "frame-src 'self' https://www.youtube.com https://codesandbox.io",
  "object-src 'none'",
  "base-uri 'self'",
  "form-action 'self'",
  "upgrade-insecure-requests",
].join("; ");
```

### Directive Explanation
| Directive | Purpose | Why Included |
|-----------|---------|--------------|
| `default-src 'self'` | Fallback for all resources | Restricts to same-origin by default |
| `script-src` | JS execution | Allows Next.js runtime + analytics |
| `style-src` | CSS loading | KaTeX, Google Fonts, Tailwind utilities |
| `img-src` | Image loading | Notion proxies, Unsplash, inline data URIs |
| `connect-src` | Fetch/XHR/WebSocket | Notion API, Supabase, Vercel analytics |
| `object-src 'none'` | Plugin execution | Blocks legacy Flash/PDF exploits |
| `upgrade-insecure-requests` | Auto HTTPS | Upgrades HTTP → HTTPS automatically |

---

## 🎯 Advanced: Nonce for Inline Scripts

If you use inline `<script>` tags, replace `'unsafe-inline'` with dynamic nonces:

```typescript
// middleware.ts
import { NextResponse } from "next/server";

export function middleware(req: NextRequest) {
  const nonce = Buffer.from(crypto.randomUUID()).toString("base64");
  const cspWithNonce = csp.replace("'unsafe-inline'", `'nonce-${nonce}'`);
  
  const res = NextResponse.next();
  res.headers.set("Content-Security-Policy", cspWithNonce);
  res.headers.set("x-nonce", nonce);
  return res;
}
```

Usage in component:
```tsx
<script nonce={headers.get("x-nonce")}>
  console.log("Safe inline script");
</script>
```

> 💡 **Pro tip**: `'unsafe-eval'` is often needed for Shiki/KaTeX dynamic grammar loading. Remove only if all assets are precompiled.

---

## 🧪 Testing & Validation

### Manual Checks
```bash
curl -I https://your-domain.com
# Verify headers in response
```

### Automated Tools
- 🔍 [Security Headers Checker](https://securityheaders.com)
- 🔍 [CSP Evaluator](https://csp-evaluator.withgoogle.com)
- 🔍 [Mozilla Observatory](https://observatory.mozilla.org)

### Browser DevTools
1. Open **Console** → CSP violations show as warnings
2. Open **Network** → Verify `Strict-Transport-Security` on first request
3. **Elements** → Check `nonce` attribute on `<script>`/`<style>`

---

## 🚨 Common CSP Violations & Fixes

| Violation | Cause | Fix |
|-----------|-------|-----|
| `Refused to load stylesheet` | Missing Google Fonts/KaTeX CSS | Add `style-src https://fonts.googleapis.com https://cdn.jsdelivr.net` |
| `Refused to load image` | Notion image proxy blocked | Add `img-src https://www.notion.so https://notion.so` |
| `eval() usage blocked` | Shiki/KaTeX dynamic parsing | Keep `'unsafe-eval'` or precompile grammars |
| `Form submission blocked` | Missing `form-action` | Add `form-action 'self'` |
| `Inline script blocked` | CSP without nonce | Use `'unsafe-inline'` temporarily, then implement nonce |

> ⚠️ **Test in staging first**. Overly strict CSP breaks functionality. Iteratively relax only what's needed.

---

## 📋 Security Checklist

- [ ] HSTS enabled with `preload` directive
- [ ] `X-Content-Type-Options: nosniff` set
- [ ] `X-Frame-Options` or `frame-ancestors` configured
- [ ] CSP tested in staging with real workflows
- [ ] No sensitive data in URLs or headers
- [ ] `Permissions-Policy` restricts unnecessary APIs
- [ ] Security score ≥ A on observatory.mozilla.org

---

*➡️ Next: Explore frontend components in [[Component Library]] or optimize performance in [[ISR & Caching Strategy]]*