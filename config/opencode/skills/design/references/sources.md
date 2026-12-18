# Sources

Grouped by what they are good for. Each entry lists the source's strength,
what is inside, how to access it, and caveats. Last surveyed December 2026.

Access legend: **F** = plain WebFetch works · **MD** = markdown endpoint ·
**B** = needs the headless browser (`scripts/look.sh`) · **MCP** = MCP
server · **$** = paid plan needed for full access.

---

## 1. Guides and principles: "what works and why"

### NN/g (Nielsen Norman Group): nngroup.com
- **Strength:** research-backed UX. It says *why* something works and cites
  studies. It is the go-to source for usability arguments, research methods,
  heuristic evaluation, IA, navigation, forms, writing for the web, AI UX,
  mobile, ecommerce and B2B.
- **Inside:** thousands of free articles and videos, organized by topic.
- **Access:** F. Articles at `https://www.nngroup.com/articles/<slug>/`.
  Topics at `https://www.nngroup.com/topic/<topic>/` (for example
  `visual-design`, `navigation`, `forms`, `mobile-and-tablet`,
  `psychology-and-ux`, `artificial-intelligence`, `heuristic-evaluation`,
  `ecommerce`, `application-design`; not every word is a topic, for example
  `/topic/login/` is a 404). The site search is JS. Use
  `websearch "nngroup <topic>"` **without** `site:` (the `site:` form returns
  junk), or take article links from a topic page, then fetch them. There is
  no llms.txt. Strip the navigation boilerplate when you read.
- **Caveats:** courses and reports are paid. Articles are free. Do not invent
  article URLs (NN/g warns that AIs hallucinate them). Find them through
  search first.

### Laws of UX: lawsofux.com
- **Strength:** about 30 named psychology laws, each with takeaways and
  sources. Use it to justify a decision quickly (Hick, Fitts, Jakob, Miller,
  Tesler, Doherty, Peak-End, Von Restorff, Gestalt grouping, Goal-Gradient,
  Zeigarnik…).
- **Access:** MD. `https://lawsofux.com/llms.txt` lists every law with a
  one-line definition. Any page returns markdown when sent with
  `Accept: text/markdown`, for example `https://lawsofux.com/fittss-law/`.
- **Caveats:** narrow by design: cognitive principles, not process or visual
  trends.

### WCAG 2.2: w3.org/WAI/WCAG22
- **Strength:** the accessibility standard. Use it for requirements,
  levels (A/AA/AAA) and techniques.
- **Access:** F/MD.
  - Machine-readable criteria: `https://www.w3.org/WAI/WCAG22/wcag.json`.
  - One criterion explained: `https://www.w3.org/WAI/WCAG22/Understanding/<slug>.html`
    (for example `contrast-minimum`, `non-text-contrast`, `target-size-minimum`,
    `focus-visible`, `focus-not-obscured-minimum`, `reflow`, `text-spacing`,
    `dragging-movements`, `consistent-help`, `accessible-authentication-minimum`,
    `redundant-entry`, `use-of-color`, `labels-or-instructions`, `error-suggestion`).
  - Quick reference (very large, 450 KB): `https://www.w3.org/WAI/WCAG22/quickref/`.
    Avoid it. Prefer the two above.
- Key numbers are in `craft.md`.

### Apple Human Interface Guidelines: developer.apple.com/design/human-interface-guidelines
- **Strength:** native conventions for iOS, iPadOS, macOS, watchOS, tvOS and
  visionOS. Covers components, layout, typography (SF, Dynamic Type), color,
  materials, motion, gestures, accessibility, app icons, platform idioms.
- **Access:** MD. Append `.md` to any HIG page:
  `https://developer.apple.com/design/human-interface-guidelines/<page>.md`
  (for example `buttons`, `color`, `typography`, `layout`, `tab-bars`,
  `sheets`, `alerts`, `onboarding`, `accessibility`, `app-icons`,
  `materials`, `motion`). The index is `…/human-interface-guidelines.md`.
  The HTML page is JS-only.
- **Caveats:** Apple-specific. Do not apply iOS idioms to Android or web
  without adapting them.

### Material Design 3: m3.material.io
- **Strength:** Google's system. It is strongest on **color roles and dynamic
  color**, tokens, the type scale, elevation, shape, motion and adaptive
  layout (window size classes), and components with do/don't guidance. Use it
  for Android and as a well-documented token architecture for any product.
- **Access:** B. The site is an Angular SPA, and fetch returns "requires
  JavaScript". Use `look.sh text https://m3.material.io/<path>`. Paths:
  `components/<name>/guidelines|specs|accessibility`, `styles/color/roles`,
  `styles/typography/type-scale-tokens`, `styles/motion/overview`,
  `foundations/layout/applying-layout/window-size-classes`. You can list the
  pages from `https://m3.material.io/sitemap.xml`.
  - Fallback (F): Material Web docs on GitHub, for example
    `https://raw.githubusercontent.com/material-components/material-web/main/docs/components/<name>.md`.
- **Caveats:** strongly opinionated. Borrow the token logic, not the Google
  look, unless you are building for Android.

---

## 2. Component systems: "how to build it well"

### shadcn/ui: ui.shadcn.com
- **Strength:** copy-in React and Tailwind components, **blocks** (complete
  dashboards, logins, sidebars), charts, theming with CSS variables, and a
  registry ecosystem. It is the default build kit for React and Tailwind web.
- **Access:** MD. `https://ui.shadcn.com/llms.txt` is the index. Every docs
  page has a `.md` version, for example
  `https://ui.shadcn.com/docs/components/dialog.md` (it redirects to
  `…/base/dialog.md`). Theming is at `…/docs/theming.md`.
  - MCP: run `npx shadcn@latest mcp`. It is local, needs no account, and
    browses, searches and installs registry items using the project's
    `components.json`.
  - CLI: `npx shadcn@latest add <component>`.
- **Caveats:** check whether the project uses the Radix or Base UI variant
  and which Tailwind version it uses before adding components.

### Radix UI: radix-ui.com
- **Strength:** Radix **Primitives** are unstyled and accessible behavior:
  focus management, keyboard, ARIA, for dialog, popover, menu, tabs and more.
  Radix **Colors** are 12-step scales where each step has a defined job (1–2
  backgrounds, 3–5 component backgrounds and states, 6–8 borders, 9–10 solid
  fills, 11–12 text). That is a ready-made method for building accessible
  palettes. Radix **Themes** is a styled component library.
- **Access:** MD for primitives:
  `https://www.radix-ui.com/primitives/docs/components/<name>.md`. F for
  Colors docs: `https://www.radix-ui.com/colors/docs/palette-composition/understanding-the-scale`,
  `…/composing-a-palette`. A custom palette generator is at
  `https://www.radix-ui.com/colors/custom`. There is no llms.txt.

---

## 3. Shipped-product libraries: "how real products solve it"

### Mobbin: mobbin.com (MCP, working on a paid plan)
- **Strength:** the largest library of real **mobile (iOS/Android) and web**
  screens, **flows** and website **sections**, with more than 600k screens.
  It is the first stop for any app pattern: login, paywall, onboarding,
  settings, checkout, empty states, navigation.
- **MCP:** endpoint `https://api.mobbin.com/mcp`, OAuth, Pro or Team plan,
  60 requests a minute. Searches need `platform: "ios" | "web"`. The MCP has
  no Android screens, although the website lists some. Tools: `search_screens` (single states),
  `search_flows` (ordered journeys), `search_sections` (website composition:
  hero, pricing, footer), plus `list_collections`,
  `get_collection_contents`, `create_collection`, `save_content` and
  `add_comment`.
- **Without MCP:** B. The public taxonomy pages show category names and
  counts, for example `https://mobbin.com/explore/mobile/screens` (screen
  types such as Login, Settings, Filter & Sort…). Most images need a login.
- **Caveats:** keep the product name and Mobbin URL for each reference. Check
  capture recency when it matters.

### Refero: refero.design ($ for MCP)
- **Strength:** **Styles** are curated visual directions ("Swiss grid
  editorial", "Quiet luxury", "Monospace & terminal", "Frosted glass",
  "Black with one accent"…) with type, palette, spacing and component feel.
  Refero also has web and iOS screens and flows with rich metadata. It is the
  best place to **pick a visual direction**.
- **MCP:** `https://api.refero.design/mcp` (OAuth or Bearer, paid). Tools:
  `refero_search_styles` → `refero_get_style` (start here for visual work),
  `refero_search_screens`, `refero_get_screen`, `refero_get_similar_screens`,
  `refero_get_screen_image`, `refero_search_flows`, `refero_get_flow`,
  `refero_search_sites`, `refero_search_apps`. Docs:
  `https://doc.refero.design/mcp/tools.md`.
- **Without MCP:** B. `https://refero.design/styles` renders publicly, with
  style chips and preview cards. Screenshot it. Also try
  `https://refero.design/llms.txt`.

### Nicelydone: nicelydone.club (MCP, $)
- **Strength:** **SaaS web-app product UI**: more than 236k screens, 8k+ flows
  and components from about 700 SaaS apps. Strong on dashboards, data tables,
  settings, billing, invites, onboarding checklists, command palettes and
  dense interface decisions.
- **MCP:** `https://mcp.nicelydone.club/mcp` (OAuth 2.1, paid). Tools:
  `search-screens`, `search-flows`, `search-components`, `search-apps`,
  `get-screen-detail`, `get-flow-detail`, `get-skill`, favorites and
  collections. Filters: category, layout, pattern, component, state, theme.
- **Without MCP:** MD/F. `https://nicelydone.club/examples.md` is a
  machine-readable index of public example pages, such as
  `…/examples/screens/<type>` and `…/examples/flows/<type>`, each with a
  description of how SaaS apps handle that type. Browse visually with
  `look.sh`. Also see `https://nicelydone.club/llms.txt`.

### SaaSFrame: saasframe.io (MCP with free tier)
- **Strength:** SaaS **marketing pages and product screens** (9k+ screens,
  660+ flows, 2.4k isolated website sections, about 400 SaaS) with **measured
  styles**: colors, fonts and radii extracted from each screen. It has a
  `design_guide` tool with benchmarks per page type, and coded component
  recreations. Use it for pricing pages, landing pages, onboarding,
  dashboards and settings, and for "apply Linear's style to X".
- **MCP:** `https://www.saasframe.io/api/mcp/pro` (OAuth, read-only). The
  free tier allows 20 calls a day, the first 3 results per search and 5
  `get_screen` calls a day. Tools: `design_guide`, `search_screens`,
  `get_screen`, `search_sections`, `search_flows`, `get_saas`,
  `get_components`, `list_categories`, `list_patterns`.
- **Without MCP:** F. `https://www.saasframe.io/llms.txt`. Category pages
  such as `…/categories/<pricing-page|landing-page|user-onboarding|dashboard|settings|empty-state>`
  have useful written intros and guides, and show 3 free examples.
  Pattern pages: `…/patterns/<name>`.

### Pixlpin: pixlpin.com (free library, MCP free tier)
- **Strength:** a broad, **free** library: about 80k app screens and flows
  from 233 apps, plus websites, **UI elements** (buttons, toggles, sliders,
  tabs, fields… 40+ types), **motion** (UI animations, site interactions,
  logo animation), **graphics** (logos, brand identity, brand guidelines, app
  icons, icon sets, illustration) and **ads** (launch films, product demos).
  It also publishes useful pattern studies (coach marks, empty states).
- **MCP:** `https://pixlpin.com/api/mcp` (no key; free tier: 2 requests and
  20 screens a day; Pro: 40 requests a day).
- **Without MCP:** F + B. Category URLs: `/designs/app/<industry>`,
  `/designs/site/<industry>`, `/designs/ui-elements/<element>`,
  `/designs/motion/<kind>`, `/designs/graphic/<kind>`, `/designs/ad/<kind>`.
  The full list is at `https://pixlpin.com/sitemap`. Screenshot these pages
  to see the designs. The index is `https://pixlpin.com/llms.txt`.

### Pttrns: pttrns.com (low priority)
- **Strength:** historically, a mobile UI pattern library with about 7k
  patterns.
- **Access:** gated behind a free account, and the public site is now mostly
  unrelated blog content. Use it only if the user has an account and asks for
  it. Mobbin, Refero and Pixlpin cover the same ground better.

---

## 4. Websites and landing pages

### Land-book: land-book.com
- **Strength:** human-curated **website and landing page** gallery, updated
  daily. You can filter by **page type** (landing, pricing, about, careers,
  sign-up, case study, blog post, product page, ecommerce, portfolio), by
  **section** (hero, features, pricing, testimonials, FAQ, footer, stats…),
  and by industry, style, typography, color and platform. It also has
  **motion**, **OG images** and **headlines** (copywriting).
- **Access:** F for structure and titles, B to see designs.
  `https://land-book.com/llms.txt`, `/design/<page-type>`, `/sections`,
  `/motion`, `/og-images`, `/headlines`, `/search?q=<terms>`,
  `/websites/<id>-<slug>` for a single site.
- **Caveats:** free accounts see limited results. Marketing sites only.

### Awwwards: awwwards.com
- **Strength:** **award-winning, high-craft and experimental** web design:
  WebGL, scroll storytelling, bold typography, motion, interaction. Each site
  page lists its **color palette (hex)**, **technologies** (GSAP, Three.js,
  Webflow…), tags and jury scores. Use it when the visual bar is "memorable",
  or for agency, portfolio, fashion, luxury and culture sites.
- **Access:** F + B. `https://www.awwwards.com/llms.txt`. Listings at
  `/websites/`, `/websites/<category>/` (for example `e-commerce`,
  `architecture`, `fashion`, `design-agencies`, `business-corporate`,
  `mobile-apps`, `interaction-design`), Sites of the Day, collections at
  `/collections/`. A single site is at `/sites/<slug>` (palette, tech, tags,
  scores). The public JSON API covers Annual Awards only
  (`/api/annual/nominees`, `/api/annual/categories`; spec at
  `/openapi.json`).
- **Caveats:** award sites often trade usability for spectacle. Borrow the
  craft, then check usability and performance.

---

## 5. Visual exploration, trends and brand

### Dribbble: dribbble.com
- **Strength:** the widest pool of **visual concepts**: UI shots, branding,
  logos, illustration, icons, motion. Use it for mood boards and aesthetic
  exploration, to see a style taken to extremes, and to find designers.
- **Access:** B only (fetch returns HTTP 202, blocked by a bot wall).
  `look.sh shot "https://dribbble.com/search/<terms-with-dashes>"`, also
  `/shots/popular/<category>` (for example `web-design`, `mobile`,
  `branding`, `illustration`, `animation`, `product-design`, `typography`).
- **Caveats:** much of it is unshipped concept work with fake data and
  optimistic contrast. Do not take UX patterns or accessibility from Dribbble.

### Recent: recent.design
- **Strength:** a tightly **curated, cross-discipline feed**: Interface,
  Branding, Motion, Illustration, Posters, Print, plus **Websites**, **App
  Icons**, **App Store Screenshots**, **OG Images** and **Launch Videos**.
  Item pages have rich text descriptions and tags (style, color,
  interaction). Good for what is fresh right now and for micro-interactions.
  It also lists notable design **agent skills** at `/skills`.
- **Access:** F for item text (`/i/<id>-<slug>` gives a description plus
  Category, Style, Color and Interaction tags). B to see the feed, which is
  image-only: `/`, `/websites`, `/app-icons`, `/app-store-screenshots`,
  `/og-images`, `/launch-videos`. There is no llms.txt.

### Fonts In Use: fontsinuse.com
- **Strength:** an independent archive of **typography in real-world use**.
  You can search by typeface, by **topic/industry** (Business/Finance,
  Technology, Food/Beverage, Fashion, Music…) and by **format**
  (Branding/Identity, Web, Software/Apps, Packaging, Posters…). It is the
  best source for **choosing and pairing typefaces** with evidence of how they
  feel in context.
- **Access:** F. Search with `https://fontsinuse.com/search?terms=<terms>`,
  which returns `/uses/<id>/<slug>`. A use page shows the typefaces used,
  credits and related uses. Typeface pages are at
  `/typefaces/<id>/<slug>` (find the id through search). Topic and format
  listings are at `/in/1/topics/<id>/<slug>` and `/in/2/formats/<id>/<slug>`
  (for example `/in/1/topics/32/technology`, `/in/1/topics/53/business-and-finance`,
  `/in/2/formats/5/advertising`; the full list of ids is linked from the
  homepage). Images need B.
- **Caveats:** many featured faces are commercial. Check licensing, or
  suggest a free alternative with a similar feel (Google Fonts, Fontshare).
