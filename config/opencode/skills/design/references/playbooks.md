# Playbooks

Recipes for common tasks. Each one says which sources to use and in what
order, and what to produce. They all run inside the core loop in SKILL.md
(frame, research, synthesize, build, critique, report).

---

## Improve or iterate on existing UI ("make this better")

1. **Look first.** Screenshot the current UI with `look.sh` (desktop,
   `--mobile`, `--dark`) and read the relevant components and tokens.
2. **Diagnose before prescribing.** Run a quick heuristic pass (NN/g 10
   heuristics plus the visual checklist in `craft.md`) and write the 3–7
   biggest problems, ranked by user impact. Typical findings: weak hierarchy,
   inconsistent spacing, too many competing accents, low contrast, missing
   states, unclear primary action, cramped density.
3. **Find 4–6 references** for the same screen type in the same product
   category (Mobbin, Nicelydone or SaaSFrame for product UI; Land-book for
   marketing). Note what they do better on exactly those problems.
4. **Make focused changes**, a few at a time, inside the existing system.
   After each batch, re-screenshot and compare before and after.
5. Report the before and after, the problems fixed, and the references used.

## Generate N variants ("make 5 versions of X")

The risk is N rearrangements of the same parts: same components, same
type, same colours, different alignment. Variants are only useful if they
explore different answers.

1. **Pin down what is fixed:** content and requirements that cannot change
   (the required actions, the auth providers, the brand mark, the platform).
   Everything else is open.
2. **Choose the axes.** Spread the variants across these:
   - **Layout and structure:** centred, left-aligned, split, bottom sheet,
     full-bleed media, multi-step compared with single step.
   - **Hierarchy:** which action leads, and how much the secondary actions
     recede.
   - **Typography:** a type-led display face compared with a quiet UI face;
     scale contrast; case and tracking.
   - **Colour and surface:** monochrome, one accent used boldly, a tinted or
     paper background, dark-first, imagery.
   - **Density and tone:** spacious and editorial compared with compact and
     utilitarian; copy voice.
   - **Platform idiom:** strict M3/HIG components compared with a
     brand-custom look.
3. **Make each variant differ from every other on at least 2 axes.** Write a
   one-line thesis per variant before building, and end it with its sources
   ("Type-led: an oversized serif statement, controls quiet below · from R1,
   R4 + paper theme"). Use reference notes, project sources, principles or
   "own judgement". If two theses sound alike, change one. If no thesis
   draws on a reference note, the research was wasted: use it, or say why
   it didn't help. Across the set, the theses draw on **at least four
   different lanes** (see `sweep.md`), and at least one draws on lane B
   (showcases). All of this goes in `NOTES.md` before any mock-up exists.
4. Make **at least one variant bold** (a direction the user would not have
   thought of), and keep **one close to the current design** as a control.
   **The bold variant does not come from shipped-app conventions.** Mobbin,
   Pixlpin, SaaSFrame and similar libraries show what is normal, which is the
   opposite of bold. Base it on one of these instead:
   - **The product's own identity:** a distinctive feature, interaction or
     concept turned into the visual. For Lectio, the RSVP focal-letter
     display or the accent that marks "your place".
   - **A showcase source:** Awwwards, Recent or Dribbble (one quick
     `look.sh` pass is enough), adapted to the product.
   Name which of the two in its thesis. If it ends up as a conventional
   layout with a different colour, it is not the bold one.
5. Hold every variant to the same bar: tokens or a deliberate departure from
   them, the must-check list, and real states. A bold variant must still pass
   contrast.
6. Render them side by side, run the must-check list on each, fix, and
   re-render.
7. Present a comparison table: variant, thesis, axes changed, sources (the
   same ones the theses named, with reference links), trade-offs, and
   must-check results. Recommend one, with the
   reason.

Ask before adding things the request did not include, such as new copy,
legal lines or extra screens. If you do add them, flag them in the report.

## Design a new screen or component

1. Frame the job of the screen: one primary action, the data shown, its
   states.
2. References: run a shipped-product search for the screen type (Mobbin
   `search_screens` or Nicelydone `search-screens`). If it has a sequence,
   also search flows.
3. Write a structure sketch in text first: regions, hierarchy, primary and
   secondary actions, and the content of each state.
4. Build with existing or shadcn components. Use Radix behavior for
   overlays, menus and tabs. Cover every state: empty, loading (skeletons for
   content longer than about 300ms), error with recovery, long content,
   permissions.
5. Critique visually against the references and iterate.

## Multi-step flow (onboarding, checkout, signup, cancel, invite, upgrade)

1. Search flows: Mobbin `search_flows`, Nicelydone `search-flows`,
   SaaSFrame `search_flows`, Refero `refero_search_flows`, Pixlpin flows.
   Compare 4–6 complete flows, not single screens.
2. Map each flow: number of steps, what is asked at each step, where value
   is shown, the skip and back paths, progress indication, and the
   completion moment.
3. Apply laws: Goal-Gradient (show progress), Hick (fewer choices per step),
   Tesler (who absorbs the complexity), Peak-End (end on a high), Zeigarnik
   (resume incomplete setup). WCAG 3.3.7 Redundant Entry and 3.3.8
   Accessible Authentication apply to signup and login.
4. Deliver the step list with a rationale, then the screens.

## Landing page or marketing site

1. Identify the audience, the offer, the single conversion action, and the
   brand tone.
2. **Structure:** browse Land-book by page type and industry, plus section
   pages (hero, features, social proof, pricing, FAQ, CTA). Mobbin
   `search_sections` and SaaSFrame `search_sections` are good for SaaS.
   Choose a section order with intent.
3. **Visual direction:** pull 2–3 directions from Refero Styles, Awwwards
   (if the bar is "memorable") and Recent. For each direction, define the
   typeface pair (check it on Fonts In Use), the palette, the imagery
   approach and the motion level.
4. **Copy:** use Land-book `/headlines` for headline patterns. Write
   benefit-first copy with a specific CTA label.
5. Build. Check LCP-friendly hero media, mobile layout and
   `prefers-reduced-motion`.

## Pricing page

Start with SaaSFrame (`design_guide` for "pricing page", then
`search_screens`, or `/categories/pricing-page` without MCP). Add Land-book
`/design/pricing-page` and Mobbin sections. Decide: the number of tiers, the
highlighted tier, a monthly or annual toggle with the savings shown, the
feature comparison table, enterprise and contact handling, and FAQ for
objections. Use Von Restorff for the recommended plan, Hick for the tier
count, and anchoring.

## Dashboard or data-dense product UI

Use Nicelydone (dashboards, tables, filters, charts), SaaSFrame dashboards
and Refero web apps. Decide information density deliberately: compact rows
around 32–40px, tabular numerals, right-aligned numbers, and sticky headers.
Prioritize: the key metrics first, then trends, then detail. For charts,
use the dataviz conventions: direct labels, restrained color, and color that
is not the only way to tell series apart.

## Mobile app (native or mobile web)

Use Mobbin (filter by platform), Refero iOS and Pixlpin apps. Then check the
platform guide (HIG `.md` pages for iOS, M3 through the browser for
Android). Check: thumb zones (Fitts), touch targets of 44pt on iOS and 48dp
on Android, safe areas, platform navigation idioms (tab bar compared with
navigation bar or rail), Dynamic Type and font scaling, and system sheets
and alerts.

## Visual direction, restyle, or "make it feel premium / playful / …"

1. Turn the adjectives into attributes: type (serif or grotesk, weight,
   tracking), palette (warm or cool, saturation, one accent or several),
   surface (flat, layered, glass, grain), shape (radius), density and
   motion.
2. Use Refero Styles (`refero_search_styles` with the adjectives, or
   screenshot `/styles`), Awwwards and Recent. Use SaaSFrame `get_saas` to
   take measured tokens from a named product ("feel like Linear").
3. Produce 2–3 directions as **token sets** (CSS variables) and apply each to
   one representative screen. Screenshot all of them and let the user pick.
4. Roll the chosen tokens through the system. Check contrast for every
   foreground and background pair.

## Brand identity (logo, palette, type, voice)

1. Write a brand brief: audience, positioning, 3–5 personality traits, the
   competitors to differ from, and where the brand will appear (app icon,
   social, print).
2. Research marks and identities on Recent (Branding, App Icons), Pixlpin
   graphic (logos, brand identity, brand guidelines) and Dribbble branding.
   Look at competitors' identities to find white space.
3. Typography: use Fonts In Use, filtered by the industry topic and by the
   Branding/Identity format. Note the licensing.
4. Deliver a mini brand sheet: logo concept directions (SVG where feasible),
   a primary and secondary palette with accessible pairings, a type pair
   with a scale, voice and tone guidance, and usage examples (an app icon,
   an OG image, a hero). Generate images only if the user asks for them.

## Design system or tokens

Use M3 (color roles, type-scale tokens, shape and elevation) for the token
architecture, Radix Colors (12-step scales) for palette mechanics, and
shadcn theming (CSS variables, light and dark) for implementation. Define
**semantic** tokens (bg, surface, text-muted, border, accent, danger…) over
primitive scales. Never use raw hex in components. Write down the scales for
spacing, radius, type and shadow.

## Typography decision

Use Fonts In Use (search the industry and the format, then look at what
pairs with what), Refero Styles and the Land-book typography filter. Choose
one or two families at most. Set a modular scale, line heights and measure
(see `craft.md`). Check the weights and language coverage you need, the
license, variable font availability, and performance (subset, `font-display`).

## Accessibility audit

1. Check the criteria in `craft.md` in code and in screenshots: contrast,
   focus, targets, labels, headings and landmarks, keyboard paths, reflow at
   320px, text spacing and reduced motion.
2. Look up details in the WCAG Understanding pages. Use Radix Primitives docs
   for correct ARIA and keyboard behavior on composite widgets.
3. Report findings with the SC number, level and severity, and a concrete
   fix. Fix them if asked.

## UX critique or review

Score against the NN/g 10 heuristics (0–4 severity each) and the relevant
Laws of UX. Compare with 3–5 shipped references for the same screen. Output:
what works, the issues ranked by severity (each with evidence, a principle
and a fix), and quick wins compared with deeper changes.

## Motion and micro-interactions

Use Recent (Motion, Interface), Pixlpin motion, Land-book `/motion` and
Awwwards (for scroll and interaction). Use M3 motion and HIG motion for
durations and easing. Motion must explain change (state, spatial
relationship, feedback), never just decorate. Respect
`prefers-reduced-motion`.
