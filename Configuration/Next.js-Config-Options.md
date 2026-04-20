# ⚙️ Next.js Config Options

`next.config.ts` controls build optimization, routing, security, and framework behavior. This guide covers essential configuration for `next-notion-cms`, with Next.js 16 & Tailwind CSS 4 compatibility notes.

> ⏱️ **Time to review**: ~15 minutes  
> 🔧 **Prerequisites**: Familiarity with TypeScript & Next.js App Router

---

## 📐 Core Configuration Structure

```typescript
// next.config.ts
import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  // 1. Build & Performance
  reactCompiler: true,
  turbopack: { /* ... */ },
  
  // 2. Image Optimization
  images: {
    remotePatterns: [
      { protocol: "https", hostname: "www.notion.so" },
      { protocol: "https", hostname: "notion.so" },
      { protocol: "https", hostname: "images.unsplash.com" },
    ],
    formats: ["image/avif", "image/webp"],
  },

  // 3. Headers & Security
  async headers() {
    return [{ source: "/:path*", headers: securityHeaders }];
  },

  // 4. Redirects & Rewrites
  async redirects() { /* ... */ },
  
  // 5. Experimental (if needed)
  experimental: {
    serverActions: { bodySizeLimit: "2mb" },
  },
};

export default nextConfig;
```

---

## 🔑 Key Configuration Sections

### 🖼️ Image Optimization (`images.remotePatterns`)
Next.js requires explicit allowlisting for external images. Notion proxies images via `www.notion.so` and `notion.so`.

```typescript
images: {
  remotePatterns: [
    { protocol: "https", hostname: "www.notion.so", pathname: "/image/**" },
    { protocol: "https", hostname: "notion.so", pathname: "/image/**" },
  ],
  deviceSizes: [640, 750, 828, 1080, 1200, 1920],
  minimumCacheTTL: 31536000, // 1 year
}
```

> 💡 **Pro tip**: Use `unoptimized: true` only if deploying to custom CDN with its own optimizer.

### 🔐 Security Headers
Inject via `async headers()` (see [[Security Headers & CSP]] for full list).

### 🔄 ISR & Caching
Override per-route in `page.tsx` using `export const revalidate = 3600;`. Config-level fallback:
```typescript
export default {
  experimental: {
    staleTimes: { dynamic: 30, static: 3600 },
  },
};
```

### 🚀 Turbopack Optimization (Next.js 16)
```typescript
turbopack: {
  rules: {
    "*.svg": { loaders: ["@svgr/webpack"], as: "*.js" },
  },
},
```

> ⚠️ **Note**: `next.config.ts` is TypeScript-native. Avoid `require()` or dynamic imports at the top level.

---

## 🌐 Environment-Specific Config

```typescript
const isProd = process.env.NODE_ENV === "production";
const isDev = process.env.NODE_ENV === "development";

export default {
  compress: isProd,
  generateBuildId: async () => isProd ? `build-${Date.now()}` : "dev",
  output: "standalone", // Required for Docker/Vercel Edge
} as NextConfig;
```

---

## 🛡️ Best Practices

| Practice | Why |
|----------|-----|
| ✅ Keep config minimal | Over-configuring causes build slowdowns |
| ✅ Use `remotePatterns` over `domains` | More secure, path-scoped allowlisting |
| ✅ Test locally with `pnpm build` | Catches config errors before deploy |
| ✅ Version control `next.config.ts` | Team consistency, CI reproducibility |
| ❌ Avoid `async` at top level | Breaks Webpack/Turbopack initialization |
| ❌ Don't hardcode secrets | Use `process.env` + validation |

---

## 🚨 Troubleshooting Config Issues

| Symptom | Cause | Fix |
|---------|-------|-----|
| `Invalid next.config.ts` | Syntax error or async top-level | Run `pnpm tsc --noEmit` to validate |
| Images 404 | Missing `remotePatterns` entry | Add exact hostname & path pattern |
| Slow builds | Heavy `webpack` config or missing cache | Enable `turbopack`, remove unnecessary loaders |
| `reactCompiler` errors | Incompatible third-party libs | Disable per-component: `// @refresh reset` |
| Redirect loop | Conflicting `redirects` + middleware | Check precedence: `next.config` → `middleware.ts` → page |

> 💡 **Pro tip**: Use `NEXT_TELEMETRY_DISABLED=1` locally to speed up dev startup.

---

*➡️ Next: Customize the design system in [[Tailwind Customization]]*