# 🌐 Autonomous Website Intelligence & Reverse Engineering System: RizKharj

> **Target URL:** `https://rizkharj.com/app/?lang=fa`  
> **Target Application:** ریزخرج (RizKharj)  
> **Inspection Timestamp:** November 2026  
> **Engine:** Playwright Chromium Headless + SQLite Evidence Database  

---

## 📌 Executive Summary

This repository contains the verified, black-box reverse-engineering intelligence package for **RizKharj**, a high-performance Persian personal finance progressive web application (PWA).

### Key Architectural Discoveries:
1. **Zero-Knowledge & Offline-First (Local-First):** The application runs 100% on the client side using browser IndexedDB and Service Worker cache. No financial records, accounts, or personal transactions are sent to a remote cloud server.
2. **App Shell Architecture:** Inlined high-performance CSS and ES6+ JavaScript bundled inside a static container delivered via Cloudflare CDN.
3. **Persian & RTL Native:** Fully configured for Persian Right-to-Left (RTL) typography featuring `Vazirmatn` and `Markazi Text` font families, Jalali Solar Calendar (گاه‌شماری هجری خورشیدی) navigation, and Toman (`تومان`) currency formatting.
4. **Adaptive Responsive UI:** Transforms from a 5-item sticky bottom TabBar on mobile viewports (`<= 600px`) to an ergonomic floating sidebar navigation on desktop viewports (`1440x900`).

---

## 📂 Deliverables Directory Structure

```
website-intelligence/
  ├── docs/
  │   ├── reconnaissance/       # Discovery, tech stack, network & security audit
  │   ├── navigation/           # Route inventory, sitemap & hierarchy
  │   ├── pages/                # Page-by-page detailed DOM & layout specs
  │   ├── components/           # UI Component catalog & state matrices
  │   ├── forms/                # Form specs, validation rules, test datasets
  │   ├── api/                  # Observed network endpoints & OpenAPI specs
  │   ├── design-system/        # CSS tokens, typography, palettes & assets
  │   ├── user-flows/           # Mermaid flowcharts of primary user journeys
  │   ├── responsive/           # Breakpoints & multi-viewport comparison
  │   ├── qa/                   # Accessibility & QA assessment
  │   ├── figma/                # Reconstruction specs ready for UI designers
  │   └── reconstruction/       # Framework-independent reconstruction blueprint
  ├── artifacts/
  │   ├── screenshots/          # Real viewport & modal evidence screenshots
  │   └── dom/                  # Raw DOM snippets captured during inspection
  ├── data/
  │   ├── exploration.db        # SQLite evidence store
  │   └── schemas/              # Relational SQL schemas
  ├── reports/
  │   ├── progress.md           # Step-by-step progress tracking
  │   ├── coverage.md           # Quantified exploration coverage metrics
  │   ├── final-report.md       # Complete intelligence audit report
  │   └── blockers.md           # Observed limitations & environment factors
  └── exports/                  # Machine-readable JSON specifications
```
