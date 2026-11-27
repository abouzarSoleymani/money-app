---
description: Production-grade React 19 & Next.js Architecture Rules
globs: ["src/**/*.{ts,tsx,js,jsx}", "app/**/*.{ts,tsx,js,jsx}", "components/**/*.{ts,tsx,js,jsx}"]
---
# React & Next.js Production Architecture Rules

- **Version Awareness:** Always inspect `package.json` to identify installed React and Next.js versions:
  - **Next.js 15+ / React 19:** `params`, `searchParams`, and `cookies()` are asynchronous and must be awaited. Use React 19 hooks (`useActionState`, `useOptimistic`, `use`) instead of deprecated APIs (`useFormState`). Follow Cache Components and modern revalidation strategies (`revalidateTag`).
  - **Next.js 14 / React 18:** Maintain backwards-compatible synchronous params and standard caching conventions.
- **Server vs. Client Components:** Default to React Server Components (RSC) for data fetching and static markup. Place `"use client"` exclusively at the leaf boundary where browser APIs, event listeners, or local state are strictly necessary.
- **Component Composition:** Adhere to Vercel composition patterns: avoid boolean prop drilling by leveraging compound components and children slots.
- **Performance & Bundle Optimization:** Follow Vercel `react-best-practices`. Avoid client-side waterfalls by parallelizing fetches with `Promise.all` and streaming with `<Suspense>`.
- **Accessibility & Design:** Follow `web-design-guidelines` for semantic HTML, keyboard focus management, ARIA roles, and responsive mobile-first layouts.
- **Verification Gate:** Zero TypeScript errors (`tsc --noEmit`), zero ESLint warnings, and all component/E2E tests passing before completing any task.
