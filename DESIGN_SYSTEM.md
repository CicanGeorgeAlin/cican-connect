# CICAN CONNECT — Visual Design System

**Direction:** Modern Dublin, subtle Irish character.  
**Brand promise:** DUBLIN, SORTED.  
**Status:** Initial visual language implemented in the static homepage.

## 1. Design principle

The interface should feel like a confident, modern Irish technology product rooted in Dublin — not a tourism site, souvenir brand or literal flag theme. The Irish tricolour is a quiet visual reference used sparingly in dividers, micro-accents and selected interaction details.

The core CICAN identity remains dark, minimal and high-contrast, with lime reserved for primary actions and signature highlights.

## 2. Colour roles

| Token | Value | Role |
|---|---|---|
| Midnight green-black | `#101713` | Hero, dark sections and primary brand canvas |
| Deep forest | `#17241C` | Hero depth and dark surfaces |
| CICAN lime | `#C9F36A` | Primary CTA, key highlight and active state |
| Irish green | `#169B62` | Subtle national reference, small icon accents and trust detail |
| Warm ivory | `#F6F5EF` | Main page background |
| Soft white | `#FFFDF7` | Cards and content surfaces |
| Irish orange | `#FF883E` | Small focus, divider and secondary accent |
| Ink | `#111713` | Main text on light surfaces |
| Muted grey-green | `#667169` | Secondary text |

White is used as breathing space and clarity, not as a large decorative block. The green-white-orange sequence appears as a thin line or tiny marker, never as a dominant page background.

## 3. Application rules

- **Header:** a very thin tricolour top rule and a small tricolour underline beneath the wordmark.
- **Hero:** retain the midnight/forest gradient and lime headline emphasis; allow only a very restrained warm glow.
- **Search:** white search surface, lime primary action and orange keyboard-focus outline.
- **Categories:** clean ivory/white cards; use small green/orange/neutral icon accents, not full-colour card fills.
- **Trust section:** soft green-tinted surface with a narrow green/orange edge detail.
- **Steps:** simple white cards with restrained Irish-inspired top rules.
- **Provider CTA:** dark forest surface with lime action and subtle green depth.
- **Footer:** thin tricolour divider; keep all copy calm and readable.
- **Mobile:** preserve the same hierarchy and restrained use of colour; do not compress the flag motif into repeated decorative elements.

## 4. Interaction and accessibility

- Lime is the primary action colour; orange is a secondary focus/attention colour.
- Keyboard focus must be visible and must not rely on colour alone.
- Respect `prefers-reduced-motion`.
- Maintain readable contrast for all text and controls.
- Do not use the tricolour as a background behind small text.
- Avoid colour-only status communication; pair status colour with words or icons.
- Keep touch targets comfortable on mobile.

## 5. Brand guardrails

- Do not use a large Irish flag as the hero background.
- Do not add shamrocks, leprechauns, Celtic clip-art or tourist clichés.
- Do not replace the CICAN lime identity with a generic all-green palette.
- Do not imply government affiliation, official endorsement or state verification.
- Use real Dublin photography when visual photography is introduced; do not invent local businesses or landmarks.

## 6. Current implementation

The static homepage now includes:
- thin tricolour rule across the top of the navigation;
- tricolour underline beneath the CICAN wordmark;
- small tricolour marker in the eyebrow labels;
- restrained warm glow in the hero;
- green/orange category icon accents;
- orange keyboard-focus outlines;
- subtle tricolour footer divider.

This is an initial implementation, not a completed brand audit. Check the actual deployed site on desktop and mobile before declaring visual QA complete.
