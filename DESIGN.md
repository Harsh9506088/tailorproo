# TailorPro design

The Tailor's Ledger, made modern. Paper surfaces and one bottle green, with
brass kept for the two things a tailor counts: tokens and money. Lists are
ruled like a ledger, not stacked in cards. An order or a customer opens as a
solid green pass, like a ticket in a wallet. Everything is said in words:
status gets a mark plus a word, and garments are drawings, not emoji.

The code is the source of truth: `lib/Core/Theme/tokens.dart` (values),
`lib/Core/Theme/tp_theme.dart` (Material theme), `lib/Core/UI/` (shared pieces).

## Colour

| Token | Hex | Use |
|---|---|---|
| `paper` | #F4F4F0 | Screen background |
| `surface` | #FFFFFF | Fields, grouped rows, sheets |
| `sunk` | #EAEAE4 | Skeletons, empty photo, keypad tray |
| `line` / `lineStrong` | #E0DFD8 / #C9C8BF | Hairlines, borders |
| `ink` / `inkMuted` / `inkFaint` | #161D19 / #545E58 / #858D88 | Text, three steps |
| `brand` | #1E4D3B | Buttons, selected states, links |
| `brandDeep` | #143628 | The pass, the status band above it |
| `brandTint` | #E2EBE5 | Selected nav item, earlier-step buttons, avatars |
| `brass` / `brassBright` / `brassTint` | #8E6A2B / #D7B26A / #F2EADA | Tokens and money owed only (bright on green) |
| `statusNew` / `statusStitching` / `statusReady` / `statusDone` | #4D5D78 / #8E6A2B / #2C7A4B / #858D88 | Status words |
| `late` | #B03E28 | Late dates, urgent, destructive actions |

Rules: green is the only brand colour. Brass never decorates. Red only means
late, urgent or delete. No gradients, no glass, no drop shadows. The one
raised element is the FAB.

## Type

Mukta throughout (bundled, Devanagari first). Numbers use tabular figures
(`TpText.figure`).

| Style | Size / weight | Use |
|---|---|---|
| `display` | 34 / 700 | The "आज" page title |
| `title` | 26 / 700 | Screen titles, the name on a pass |
| `heading` | 20 / 700 | Section names |
| `bodyStrong` | 17 / 600 | Row titles, fact values |
| `body` | 17 / 400 | Text, fact labels |
| `label` | 15 / 600 | Field labels, status words, tabs |
| `caption` | 14 / 500 | Secondary lines, units |

The body text is 17 because the users read Hindi on budget phones, often at arm's length.

## Space and shape

Spacing: 4, 8, 12, 16, **20 (screen gutter)**, 24, 32, 48. Radius: 12 for
controls, 16 for grouped rows and item sheets, 20 for bottom sheets. Primary
buttons are 56 tall; compact row actions are 44.

## Components

- **AppHeader** (`lib/Widget/AppHeader.dart`): the title written on the page, with an optional back button and actions. It has no banner.
- **OrderPass / CustomerPass**: a solid `brandDeep` block that scrolls with the page, with a fixed green band under the status bar. It holds the token or avatar, the name, then status, date and urgency, then money (owed in brass), or call and WhatsApp.
- **OrderToken**: the order id in a brass ring, the number said aloud and written on the cloth tag.
- **StatusLabel**: a mark that is hollow, half, full, a check or a cross, plus the word. It reads without colour.
- **GarmentGlyph**: line drawings on a 24-unit grid for shirt, kurta, blouse, trouser, pyjama, dress, coat and saree. Anything else falls back to a hanger.
- **Ruled rows** (`OrderSummaryTile`, Today rows, customer rows): token or avatar, then title, then a meta line, with hairlines indented past the leading mark.
- **GroupedRows + FactRow**: one white sheet with hairlines, for facts that belong together (order details, profile, settings). This is the only container used for grouping.
- **Item sheet**: a garment drawing, name × count and price, then measurements laid out name-over-number, like a notebook.
- **Stage strip**: four bars with the step names; the current step's name is in ink.
- **NextStepButton**: the one next action. Hand-over is solid green; earlier steps are tinted.
- **EmptyNote, ErrorNote, RowsSkeleton**: one quiet line each. An error always offers a retry.
- **NavigationBar**: Material, on the screen edge, every tab labelled.

## Motion and feedback

200–240 ms ease-out for folding sections, stage bars and arrow turns. A
selection haptic fires on tabs, filters and the language switch. Loading uses
skeleton rows for lists and a thin spinner inside the pressed button, never a
full-screen overlay.
