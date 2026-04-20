# 📖 Glossary of Terms

A reference for technical terms, acronyms, and project-specific vocabulary used in `next-notion-cms` documentation.

> 🔍 **Tip**: Terms are alphabetized. Click internal `[[links]]` to jump to related guides.

---

## A

### **App Router**
The file-system-based routing system in Next.js 13+ where routes are defined by folder structure (`app/blog/page.tsx` → `/blog`). Supports Server Components, streaming, and nested layouts.  
🔗 [[Project Structure Deep Dive]]

### **Authors Database**
A Notion database storing author profiles (name, bio, avatar, social links). Related to content databases via `Relation` property to enable multi-author attribution.  
🔗 [[Authors Database Setup]]

---

## B

### **Better Auth**
A type-safe, adapter-based authentication library for Next.js. Handles sessions, OAuth, email/password, and integrates with Supabase via Drizzle ORM.  
🔗 [[Better Auth Configuration]]

### **Block**
A unit of content in Notion (paragraph, heading, code, image, etc.). The CMS transforms Notion blocks into React components via custom renderers.  
🔗 [[Notion Block Support]]

### **Bundle Analysis**
The process of measuring JavaScript/CSS bundle sizes to optimize load performance. Run via `ANALYZE=true pnpm build`.  
🔗 [[Performance Optimization]]

---

## C

### **CSP (Content Security Policy)**
An HTTP header that restricts resource loading (scripts, styles, images) to prevent XSS attacks. Configured in `next.config.ts`.  
🔗 [[Security Headers & CSP]]

### **CSS Variables (Custom Properties)**
Named values defined in CSS (`--color-primary: oklch(...)`) that enable theming, dark mode, and dynamic styling without JS. Used extensively in Tailwind CSS 4.  
🔗 [[Design System & Theming]]

### **Custom Transformer**
A function that converts raw Notion API responses into typed, optimized data structures for Next.js. Extensible via the registry pattern.  
🔗 [[Custom Content Transformers]]

---

## D

### **Drizzle ORM**
A TypeScript-first ORM for SQL databases. Provides type-safe queries, schema definitions, and migration tooling. Used with Supabase PostgreSQL.  
🔗 [[Drizzle ORM Migrations]]

### **Dynamic Import**
A code-splitting technique using `next/dynamic` to load components only when needed, reducing initial bundle size.  
🔗 [[Performance Optimization]]

---

## E

### **Environment Variables**
Configuration values stored outside code (`.env.local`, Vercel Dashboard). Prefix with `NEXT_PUBLIC_` to expose to client; others remain server-only.  
🔗 [[Environment Variables Reference]]

### **Edge Function**
Serverless code that runs on Vercel's global edge network, close to users. Used for auth middleware, revalidation triggers, and lightweight APIs.  
🔗 [[Vercel Deployment Guide]]

---

## H

### **Hydration**
The process where React attaches event listeners to server-rendered HTML on the client. Mismatches between server/client output cause hydration errors.  
🔗 [[Debugging Tips]]

### **HSTS (HTTP Strict Transport Security)**
A security header that forces browsers to use HTTPS only. Configured via `next.config.ts` headers.  
🔗 [[Security Headers & CSP]]

---

## I

### **ISR (Incremental Static Regeneration)**
A Next.js feature that statically generates pages at build time, then revalidates them in the background after a set interval (`revalidate = 3600`). Enables fast, fresh content without full rebuilds.  
🔗 [[ISR & Caching Strategy]]

### **Internal Integration**
A Notion API credential with read/write permissions to specific databases. Created at [notion.so/my-integrations](https://www.notion.so/my-integrations).  
🔗 [[Prerequisites]]

---

## K

### **KaTeX**
A fast, lightweight library for rendering LaTeX math equations in the browser. Integrated via `rehype-katex` for Notion equation blocks.  
🔗 [[KaTeX Math Rendering]]

---

## N

### **Notion API**
The REST API provided by Notion for reading/writing databases and pages. The CMS uses `@notionhq/client` to fetch content.  
🔗 [[Notion API Issues]]

### **Notion Block Support**
The mapping between Notion block types (paragraph, code, callout, etc.) and React components. Determines how content renders on the site.  
🔗 [[Notion Block Support]]

---

## O

### **OAuth Provider**
A third-party service (Google, GitHub, Discord) that handles user authentication. Integrated via Better Auth plugins.  
🔗 [[OAuth Providers Setup]]

### **OKLCH**
A perceptually uniform color space (Lightness, Chroma, Hue) used in Tailwind CSS 4 for consistent, accessible color theming across light/dark modes.  
🔗 [[Design System & Theming]]

### **On-Demand Revalidation**
A manual trigger to refresh ISR-cached content before the timer expires. Called via `/api/revalidate` endpoint.  
🔗 [[ISR & Caching Strategy]]

---

## P

### **PKCE (Proof Key for Code Exchange)**
A security extension for OAuth that prevents authorization code interception attacks. Handled automatically by Better Auth.  
🔗 [[OAuth Providers Setup]]

### **PWA (Progressive Web App)**
A web app that can be installed on devices, work offline, and send push notifications. Supported via manifest.json and service workers.  
🔗 [[Roadmap]]

---

## R

### **Revalidation**
The process of regenerating statically cached content. Can be time-based (ISR) or manual (on-demand).  
🔗 [[ISR & Caching Strategy]]

### **RLS (Row Level Security)**
A PostgreSQL feature that restricts which rows a user can access. Used in Supabase to isolate user data.  
🔗 [[Supabase Setup Guide]]

### **Rollup**
A Notion property type that aggregates data from related databases (e.g., count of posts per author). Optional for analytics.  
🔗 [[Database Schema Reference]]

---

## S

### **Server Component**
A React component that renders on the server, with no client JavaScript. Default in Next.js App Router. Used for data fetching and static UI.  
🔗 [[Project Structure Deep Dive]]

### **Shiki**
A syntax highlighter that uses VS Code themes and TextMate grammars. Lazy-loaded in the CMS for beautiful, theme-accurate code blocks.  
🔗 [[Shiki Syntax Highlighting]]

### **Slug**
A URL-friendly identifier for content (e.g., `building-notion-cms`). Stored as a `Text` property in Notion databases.  
🔗 [[Database Schema Reference]]

### **Supabase**
An open-source Firebase alternative providing PostgreSQL, auth, storage, and real-time features. Used as the database backend.  
🔗 [[Supabase Setup Guide]]

---

## T

### **Tailwind CSS 4**
The latest version of the utility-first CSS framework, featuring CSS-first configuration via `@theme` and `@utility` directives.  
🔗 [[Tailwind Customization]]

### **Transformer**
A function that converts raw API data into a typed, UI-ready format. Used to normalize Notion responses before rendering.  
🔗 [[Custom Content Transformers]]

### **TTFB (Time to First Byte)**
A performance metric measuring how long it takes for the first byte of a response to reach the browser. Target: < 800ms.  
🔗 [[Performance Debugging]]

---

## Z

### **Zod**
A TypeScript-first schema validation library. Used to validate environment variables, API inputs, and Notion property mappings at runtime.  
🔗 [[Environment Variables Reference]]

---

## 🔗 Quick Reference Tables

### Core Technologies
| Term | Purpose | Link |
|------|---------|------|
| Next.js 16 | React framework with App Router, ISR, Edge | [[Next.js Config Options]] |
| Tailwind CSS 4 | Utility-first styling with CSS variables | [[Tailwind Customization]] |
| Better Auth | Authentication library with adapter support | [[Better Auth Configuration]] |
| Supabase | PostgreSQL database + auth + storage | [[Supabase Setup Guide]] |
| Drizzle ORM | Type-safe SQL queries and migrations | [[Drizzle ORM Migrations]] |
| Notion API | Headless CMS backend | [[Notion CMS Setup]] |

### Performance Metrics
| Acronym | Full Name | Target | Tool |
|---------|-----------|--------|------|
| LCP | Largest Contentful Paint | < 2.5s | Lighthouse |
| FID | First Input Delay | < 100ms | Chrome UX Report |
| CLS | Cumulative Layout Shift | < 0.1 | DevTools |
| INP | Interaction to Next Paint | < 200ms | Web Vitals |
| TTFB | Time to First Byte | < 800ms | curl / DevTools |

---

> 💡 **Contribute**: Missing a term? Edit this page or suggest additions via [[Issue Reporting Template]].

---

*➡️ Return to [[Home]] or explore [[Architecture]] for system design details*