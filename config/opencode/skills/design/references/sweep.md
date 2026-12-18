# The research sweep

Good design ideas often come from outside the exact domain: a fashion site's
type, a music app's motion, a SaaS form's polish. One pattern library alone
pulls everything toward the median. The sweep makes every design task look
across **six lanes**, quickly, and write down what each lane gave.

Budget: about 3–5 minutes. Use `look.sh sheet` (several pages in one
browser session, viewed as one image) rather than many single screenshots.
Scan the sheet, then open only the 1–3 most promising items in detail.

## Which lanes, by task

| Task | Lanes in scope |
|---|---|
| Tweak or bug fix (spacing, a colour, one state) | none required; C if you touch a component |
| New or improved screen, component or flow | A, C, E, F; add B if visual quality matters |
| Variants, explorations, visual direction, restyle, landing page, brand | **all six** |

Every lane in scope must end up in `NOTES.md`: at least one reference note,
or an explicit "nothing transferable, because …". A lane is never skipped
silently. Things from another domain count: write what transfers ("Awwwards
fashion site: oversized serif cropped by the viewport; transfer: let the
wordmark bleed off the edge").

## Lanes and entry points

`S=~/.config/opencode/skills/design/scripts/look.sh`. URL details are in
`sources.md`.

### A · Shipped products: what is normal and proven
- **Mobbin MCP:** `search_screens` / `search_flows` (`platform: "ios" | "web"`),
  `search_sections` for websites. 1–3 focused queries.
- **SaaSFrame MCP** (web and SaaS): `design_guide` for the screen type, then
  `search_screens`. Free tier: 20 calls a day.
- **Pixlpin:** MCP (2 requests a day), or sheet its category pages:
  `pixlpin.com/designs/app/<industry>`, `/designs/ui-elements/<element>`.
- **Nicelydone** (SaaS): sheet `nicelydone.club/examples/screens/<type>`
  (types are listed in `nicelydone.club/examples.md`).

### B · Showcases: creative push, taste, the bold idea
Look at at least two of these:
- **Dribbble:** `https://dribbble.com/search/<terms-with-dashes>` (browser only).
- **Awwwards:** `https://www.awwwards.com/websites/<category>/`, or Sites of
  the Day at `/websites/sites_of_the_day/`. Open one site with `look.sh both`
  to get its palette and tech.
- **Recent:** `https://recent.design/` (feed), `/websites`, `/app-icons`,
  `/app-store-screenshots`, `/og-images`, `/launch-videos`.
- **Land-book:** its pages show a bot check to the headless browser, so
  WebFetch `https://land-book.com/design/<page-type>` (or `/search?q=…`), pull
  the `https://cdn.land-book.com/image/1200x0/website/…webp` thumbnails out
  of the HTML, and pass 4–9 of them to `look.sh sheet`.
- **Refero Styles:** `https://refero.design/styles` (browser), for named
  visual directions.

### C · Component polish: how good details are built
- **shadcn/ui blocks:** list them at `https://ui.shadcn.com/blocks/<category>`
  (login, signup, sidebar, dashboard, …; WebFetch and grep for
  `<category>-0N`). See each one rendered at
  `https://ui.shadcn.com/view/new-york-v4/<block>`, which works in a sheet.
  Code: `https://ui.shadcn.com/r/styles/new-york-v4/<block>.json`.
  Components: `https://ui.shadcn.com/docs/components/<name>.md`.
- **Radix:** the Themes playground `https://www.radix-ui.com/themes/playground`
  shows every component, radius and scaling in one page. Behaviour and
  accessibility are in `…/primitives/docs/components/<name>.md`. Palette
  steps are in the Colors docs.
- Look for: field and label anatomy, focus rings, hover and disabled states,
  spacing rhythm, icon sizing in buttons, divider treatments, empty and
  error states.

### D · Typography
- **Fonts In Use:** `https://fontsinuse.com/search?terms=<industry or mood>`,
  then 2–3 use pages for pairings in context.
- Refero Styles and Awwwards (the font filter) for type-led directions.
- Note the licence, and a free alternative if the face is commercial.

### E · Principles: why, with a citation
- **Laws of UX:** `https://lawsofux.com/llms.txt`. Pick the 1–3 laws that bear
  on the decision.
- **NN/g:** `websearch "nngroup <topic>"`, **without** the `site:`
  operator, which returns junk (for example "nngroup social login sign in
  buttons" finds the login-forms checklist). Fallback: WebFetch a topic page,
  `https://www.nngroup.com/topic/<topic>/` (`forms`, `visual-design`,
  `mobile-and-tablet`, `navigation`, `psychology-and-ux`, …; the slugs are
  listed at `/articles/`), and take article links from it. Then fetch one
  article. Never guess article URLs.
- **WCAG:** the Understanding page for any criterion a decision depends on.
- A principle note says which decision it changed ("E1 Hick: only two
  providers get full-width buttons").

### F · Platform
- **Apple HIG:** `https://developer.apple.com/design/human-interface-guidelines/<page>.md`.
- **Material 3:** `$S text https://m3.material.io/components/<name>/specs`
  (also `/guidelines`).
- Check sizes, shapes, navigation idiom and system components for the
  target platform.

## A typical sweep for one screen

```bash
# B + C in one image: showcases and polished components side by side
$S sheet /tmp/design-x/sweep-1.png \
  "https://dribbble.com/search/<screen-type>" \
  "https://www.awwwards.com/websites/<category>/" \
  "https://recent.design/" \
  "https://refero.design/styles" \
  "https://ui.shadcn.com/view/new-york-v4/<block>" \
  "https://www.radix-ui.com/themes/playground"
```

Add a second sheet of Land-book thumbnails and Pixlpin or Nicelydone
category pages for A and B. Run the Mobbin and SaaSFrame MCP queries in
parallel. Fetch the E and F pages as text. Then write `NOTES.md`.
