---
name: frontend-design
description: Guidance for intentional, restrained, and distinctive UI design and CSS craft when building new interfaces or refining existing ones. Helps avoid generic AI UI patterns, respect existing design systems, and produce clear, functional layouts and copy.
---

# Frontend Design

Design every visual choice to orient the user, communicate state, and reduce cognitive friction. Apply the "motivated move" rule: if a border, badge, gradient, animation, or label does not clarify hierarchy, state, or the next user action, cut it.

## 1. Inspect the Project First

Before proposing tokens or writing CSS, inspect the repository (`package.json`, stylesheets, CSS custom properties, theme/Tailwind config, component library, icon set, and existing views).

- In an existing project, extend and respect its design system, spacing scale, typography, and component patterns instead of inventing a parallel visual language.
- Only design a fresh visual identity from scratch on greenfield projects or when a redesign is explicitly requested.
- Never ask the user for framework, styling, or icon details you can check directly in the repository.

## 2. Ground the Design in Subject Matter and Task

- Derive aesthetic and structural choices from the product's domain, audience, and primary user job, not from generic SaaS templates.
- Build with real or realistic domain content rather than placeholder fluff.
- Optimize for real work rather than "work-like" polish: a dashboard or tool exists to support decisions and actions, not to mimic a marketing screenshot.
- Familiar, consistent UX patterns are a strength, not slop. Avoid novelty that hurts usability.

## 3. Plan Before Building

For non-trivial UI work, align on a compact design plan before writing code (or build and verify one reference view/token set before expanding across screens):

- **Palette:** 4-6 semantic color roles (background/surface, elevated surface, primary text, muted text, border, one deliberate accent, plus semantic status colors where needed).
- **Typography:** 1-2 deliberate font families with clear hierarchy, weights, and spacing.
- **Layout:** Primary workspace vs. secondary details, alignment, and responsive behavior.
- **Focal point:** Spend boldness in one place and keep the surrounding chrome quiet.

Review the plan against the brief and the anti-patterns below before implementing. For complex screens, iterate in small, verifiable steps instead of trying to one-shot the entire UI.

## 4. Layout, CSS, and Visual Craft

- **Whitespace and hierarchy over card wrapping:** Separate content using spacing, typographic contrast, and subtle dividers before reaching for bordered cards (`border`, `rounded-xl`, `shadow-sm`). Avoid nesting cards inside cards or defaulting to uniform `auto-fit` card grids when an asymmetric layout better reflects content priority.
- **Color discipline:** Ground palettes in high-contrast neutrals with one deliberate accent color. Prefer flat, confident solid colors over gradients; only use gradients when they serve a clear visual purpose.
- **Typography:** Keep body copy line lengths readable (under ~80 characters; give serif body copy slightly more line-height than sans-serif). Avoid accenting a single word in a headline with a different color or italic style as a default habit.
- **CSS structure:** Keep selector specificity low and predictable so layout, utility, and component rules do not cancel each other out (especially padding and margin between sections). Reuse design tokens and CSS custom properties.
- **Motion:** Use motion sparingly. Transitions that answer a user action (opening, expanding, confirming) are helpful when they show what changed. Avoid blanket fade-and-slide-up entrances on every section or hover lifts on every element.
- **Quality floor:** Build responsive layouts down to mobile, accessible color contrast, visible keyboard focus states, and `prefers-reduced-motion` support without needing to announce it.

## 5. UI Anti-Patterns to Avoid

Do not spend design freedom on these default LLM habits unless the brief explicitly asks for them:

- **Generic palette and chrome defaults:** Unprovoked indigo/violet (`#6366f1`/`#8b5cf6`) gradients and blurred aurora blobs; or over-correcting into the warm cream (`#F4F1EA`) + editorial serif + terracotta/sage template when it does not fit the domain.
- **Tactical furniture and eyebrows:** Tracked-out ALL-CAPS monospace eyebrows above every heading, decorative `//` prefixes, middle-dot meta strings (`A · B · C`), `→` appended to links/buttons, or `01 / 02 / 03` numbering on content that is not actually a sequence.
- **Fake telemetry and pulsing badges:** Pulsing status dots or `ACTIVE`, `LIVE`, `VERIFIED`, and `SYSTEM READY` pills on normal or static states. Reserve badges for dynamic, critical, or non-default states (`ERROR`, `DISCONNECTED`, `SYNCING`, `UNSAVED`).
- **Emoji over-decoration:** Do not put emojis in headings, navigation items, or controls. Use a single consistent icon set matching the project, and only where an icon genuinely aids scanning.
- **Context leakage in copy:** Never bleed prompt instructions, tech stack, build tools, or internal database field names into user-facing text (e.g., *"Processed client-side"*, *"Built with ..."*, or raw enum names as labels).
- **Performative marketing copy and redundant hints:** Avoid vacuous buzzwords (*elevate, supercharge, unleash, streamline, empower, unlock, seamless*), filler greetings, helper sentences beside a button that just repeat the button label, and disabled buttons labeled with instructions.

## 6. UI Copywriting

- Write from the end user's perspective in plain, literal language.
- Use active, specific verbs for actions (*Save changes*, *Publish*, *Delete project*, not *Submit*) and keep action vocabulary consistent across buttons, headings, and feedback messages.
- Treat errors and empty states as clear next steps: state what happened and how to fix or proceed, without apologizing or adding filler.

## 7. Pre-Ship Self-Critique

Before wrapping up, run an explicit keep/remove audit over visible elements and strings:

- **Motivation:** Does every border, card, gradient, badge, and animation communicate state or hierarchy? If it only exists to show off or fill space, delete it.
- **Hand-coded test:** Would you have added this element if writing the UI by hand? If not, remove it.
- **Copy check:** Is every label and sentence focused on the user's task, free of context leakage and marketing filler?
- **Visual check:** When a local dev server and headless browser verification are available, inspect the rendered UI (desktop and mobile viewports) to catch spacing, contrast, overflow, and hierarchy issues before finishing.
