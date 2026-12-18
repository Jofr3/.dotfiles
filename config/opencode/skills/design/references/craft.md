# Craft baseline

A working baseline you can use without fetching anything. When a decision
is contested or needs a citation, fetch the primary source (links in
`sources.md`).

## NN/g: 10 usability heuristics (Nielsen)

1. **Visibility of system status:** timely feedback for every action and
   every wait.
2. **Match with the real world:** the user's language and concepts, in a
   natural order.
3. **User control and freedom:** undo, cancel, back, and clear exits.
4. **Consistency and standards:** internal consistency and platform
   conventions (Jakob's Law).
5. **Error prevention:** constraints, good defaults, confirmation for
   destructive actions.
6. **Recognition rather than recall:** keep options, recent items and
   context visible.
7. **Flexibility and efficiency:** shortcuts, bulk actions, a command palette
   for experts.
8. **Aesthetic and minimalist design:** every element competes for
   attention, so cut what does not serve the task.
9. **Help users recognize, diagnose and recover from errors:** plain
   language, the cause, the fix.
10. **Help and documentation:** in context, searchable, task-focused.

Severity scale: 0 not a problem · 1 cosmetic · 2 minor · 3 major · 4 catastrophe.

## Laws of UX: the ones you will use most

- **Jakob:** users expect your UI to work like the ones they already know.
  Innovate in value, not in basic patterns.
- **Hick:** decision time grows with the number of choices. Reduce them,
  chunk them, highlight a recommended option.
- **Fitts:** targets that are bigger and closer are faster to hit. Put
  primary actions in easy reach.
- **Miller / chunking / working memory:** group information and do not make
  people hold state in their heads.
- **Tesler:** complexity cannot be removed, only moved. The system should
  absorb it.
- **Doherty threshold:** keep responses under 400ms, or show progress and
  use optimistic UI.
- **Gestalt:** proximity, similarity, common region and uniform
  connectedness. Spacing and containers *are* the grouping.
- **Von Restorff:** the one item that differs gets noticed. Use this for the
  primary CTA, and use it once.
- **Serial position:** first and last items are remembered best. Put key
  navigation at the ends.
- **Goal-gradient / Zeigarnik:** progress motivates, and unfinished tasks
  stay in mind. Show progress and support resuming.
- **Peak-end:** people judge an experience by its peak and its end. Polish
  success states.
- **Aesthetic-usability:** attractive UI is perceived as easier to use, and
  hides problems in testing.
- **Postel:** be liberal in the input you accept (formats, paste) and strict
  in the output you produce.
- **Pareto / Occam:** optimize the 20% of features used 80% of the time, and
  choose the simplest solution that works.

## WCAG 2.2 AA: numbers to remember

| Criterion | Requirement |
|---|---|
| 1.4.3 Contrast (min) | Text 4.5:1. Large text (≥24px, or ≥18.66px bold) 3:1 |
| 1.4.11 Non-text contrast | UI component boundaries, states, focus indicators and meaningful graphics 3:1 against adjacent colors |
| 1.4.1 Use of color | Color is never the only signal (add an icon, text or pattern) |
| 1.4.4 Resize text | Usable at 200% zoom |
| 1.4.10 Reflow | No 2D scrolling at a 320 CSS px width (except data tables, maps…) |
| 1.4.12 Text spacing | Survives line-height 1.5, paragraph spacing 2×, letter-spacing 0.12em, word-spacing 0.16em |
| 1.4.13 Content on hover/focus | Dismissible, hoverable, persistent |
| 2.1.1 Keyboard | Everything operable by keyboard, with no traps (2.1.2) |
| 2.4.3 / 2.4.7 | Logical focus order and a visible focus indicator |
| 2.4.11 Focus not obscured (min) | A focused element is not fully hidden by sticky headers, footers or overlays |
| 2.5.7 Dragging movements | A single-pointer alternative to every drag |
| 2.5.8 Target size (min) | ≥24×24 CSS px, or enough spacing (platforms ask for more: 44pt iOS, 48dp Android) |
| 3.2.6 Consistent help | Help is in the same place across pages |
| 3.3.1–3.3.3 | Errors identified in text, with labels or instructions and suggestions |
| 3.3.7 Redundant entry | Do not make users re-enter information already given |
| 3.3.8 Accessible authentication (min) | No cognitive tests: allow paste, password managers, passkeys |
| 4.1.2 Name, role, value | Native elements, or correct ARIA (follow Radix Primitives behavior) |

Also: `prefers-reduced-motion`, no flashing more than 3 times a second
(2.3.1), meaningful alt text, and one `h1` with a logical heading outline
and landmarks.

## Visual design checklist

**Hierarchy**
- Each screen has one obvious primary action. Secondary actions are visibly
  quieter.
- Squint test: is the most important thing still the most prominent?
- Create hierarchy with size, weight, color and space, in that order of
  restraint. Not everything can be bold.

**Layout and spacing**
- Use a spacing scale on a 4px base (4, 8, 12, 16, 24, 32, 48, 64, 96…).
  Spacing between groups is larger than spacing inside a group (proximity).
- Align to a grid. Make edges line up across sections. Avoid near-misses of
  1–3px.
- Keep text measure to 45–75 characters for body copy. Constrain content
  width on wide screens.
- Make density a deliberate choice: comfortable for consumer and marketing
  UI, compact for pro tools and data.

**Typography**
- Use one or two families. A type scale with a ratio of about 1.2–1.333 works
  for product UI, and a larger one for marketing.
- Body text is 16px or more on web. Line height is about 1.4–1.6 for body
  and 1.1–1.25 for headings. Use slight negative tracking on large display
  sizes.
- Use tabular numerals for data, columns and prices. Use real quotes and
  dashes. Avoid long all-caps runs (or track them out a little if used).
- Use a few weights with clear jumps (for example 400 and 600), not five
  similar ones.

**Color**
- Build on semantic roles (background, surface, text, muted text, border,
  accent, success, warning, danger, info) mapped to scales. Radix's 12 steps
  and M3's roles are good models.
- Use one primary accent and spend it on interactive and important
  elements. Most of the UI is neutral.
- Design dark mode deliberately: do not simply invert, use lifted surfaces
  instead of shadows, and desaturate accents a little.
- Verify every text and background pair for contrast, including muted text,
  placeholder text and disabled states (disabled is exempt, but it must still
  be legible as disabled).
- Prefer OKLCH for building perceptually even scales.

**Shape, depth and detail**
- Use a consistent radius scale, with nested radius = outer radius − padding.
- Use one subtle shadow language, or borders. Do not mix many styles.
- Icons come from one family, at a consistent stroke and size, optically
  aligned with text.
- Set images to a consistent aspect ratio with `object-fit`, and avoid
  layout shift.

**States** (check every one): default, hover, active, focus-visible,
disabled, loading, empty, error, success, selected, read-only, skeleton,
overflow and truncation, very long or very short content, no permission,
offline.

**Copy:** labels are verbs ("Create project", not "Submit"). Errors say
what happened and how to fix it. Empty states explain and offer the next
action. Use sentence case.

## Motion

- Durations: 100–200ms for micro feedback (hover, press, toggle),
  200–300ms for component transitions (menus, popovers), 300–500ms for
  larger layout and page transitions. Exits are faster than entrances.
- Easing: ease-out (decelerate) for elements entering, ease-in for elements
  leaving, standard ease-in-out for moves. Avoid linear except for
  progress.
- Animate `transform` and `opacity`. Respect `prefers-reduced-motion` with
  a reduced or instant alternative.
- Motion should communicate cause and effect, spatial origin or feedback.
  If it explains nothing, cut it.

## Common AI-default smells to avoid

Purple-to-blue gradients on everything. A centered hero with a generic
headline and three identical feature cards. Glassmorphism with no reason.
Gray text on gray backgrounds. Uniform radius and shadow everywhere. Emoji
as icons. Lorem ipsum or "John Doe" data in reviews. Every element the same
visual weight. Over-animated entrances. Hero copy like "Unlock the power
of…". Before calling anything done, compare it with real references.
