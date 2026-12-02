# UI upgrade plan

**Goal:** a tailor who reads little should be able to take an order, record payment and mark it delivered without help, in Hindi, with big touch targets. The app should feel calm and premium.

**Who uses it:** small-shop tailors in India, on budget Android phones, often in a busy shop with one hand free, more comfortable in Hindi than English, and used to WhatsApp, not to forms.

## What's wrong today (seen on the emulator, 2 Dec 2026)
| Problem | Where | Why it hurts |
|---|---|---|
| Screen titles are dark green on a near-black header | Orders, Customers, Settings, New Order | The title is nearly unreadable, so the user can't tell where they are |
| Bottom tabs show a word only on the selected tab | Every screen | Icons alone are guesswork for this audience |
| Small grey text (11–12 px) for important hints and labels | Cards, settings, form hints | Hard to read on a cheap screen in a bright shop |
| New Order is one long form (3.5k lines of code): customer, sizes, photo, priority, date, money | `CreateOrderScreen` | Too many choices at once, and easy to miss a field |
| App froze ("isn't responding") on New Order, and the order list kept spinning | New Order, Orders | Feels broken. Shopkeepers will stop trusting it |
| Fixed 2.4 s splash, then skeleton loaders | Launch | Slow to start on every open |
| Login needs a password, and rejects valid-looking test numbers | Login | Passwords are forgotten. Phone OTP is what users expect |
| English by default, Hindi behind a small toggle | First run, Settings | The main audience starts in the wrong language |
| "Are you sure?" dialogs, and no undo | Logout, delete | Interrupts without protecting anything |

## Principles
1. **One screen, one job, one big button.** Every screen has one obvious next step at the bottom, at least 56 dp tall.
2. **Pictures and words together, never icons alone.** Garments are shown as pictures (shirt, pant, kurta, blouse, lehenga), and every icon has a label.
3. **Hindi first.** Ask for the language on first launch with large buttons ("हिंदी", "English"). Later add Marathi, Gujarati, Bengali and Tamil.
4. **Type as little as possible.** Use a number keypad for sizes and money. Offer quick choices for dates ("3 दिन", "1 हफ्ता"). Remember the customer's last measurements. Accept a photo of the paper slip, and voice for names and notes (`speech_to_text` is already a dependency).
5. **Big and high-contrast.** Body text at least 16 sp, key numbers 24 sp or more. Dark text on light surfaces, WCAG AA contrast. Respect the phone's font size setting.
6. **Confirm by showing, not asking.** After an action, show a green tick with a short vibration and an "Undo" for 5 seconds, instead of "Are you sure?".
7. **Premium through restraint.** Keep the green and gold brand. Use one type family that covers Devanagari and Latin (e.g. Mukta or Hind), a fixed spacing scale, soft shadows, and quick, quiet motion. Empty states get a friendly illustration and one action.

## The new core flows
**Home: "Today".** Three large tiles: **New order** · **Deliveries due today** (count) · **Money pending** (₹ total). Below them, today's deliveries as big cards with the customer's name, the garment pictures and one "Ready" / "Delivered" button.

**New order: a step-by-step wizard,** one step per screen, with a progress bar and a back arrow:
1. **Customer:** search by phone digits, or add a new one with just a name and number (voice allowed).
2. **What to stitch:** a picture grid of garments, then a quantity stepper.
3. **Measurements:** a body outline with the measurement points. A big keypad with ¼ ½ ¾ keys, since tailors work in fractions of an inch. The last measurements are pre-filled, with a "Same as last time" button.
4. **Design:** an optional reference photo, with notes by voice.
5. **Delivery date:** quick chips, or a calendar.
6. **Money:** total and advance on a keypad, with the balance shown large.
7. **Done:** a summary card, and **Send on WhatsApp** to the customer.

Quick order (photo of the slip) stays as the fastest path, offered first.

**Orders:** big status buttons with a colour and an icon each (Pending → Stitching → Ready → Delivered), changed with one tap. Marking an order Ready offers to message the customer. Filters are tabs with counts, not small chips.

**Customer page:** their photo or initial, a call or WhatsApp button, their last measurements per garment, and their orders with the balance due.

**Login:** a phone number plus an OTP over SMS or WhatsApp, with no password. The unused `OtpScreen` is a start, but this needs backend work.

## Phases
| Phase | Scope | Est. |
|---|---|---|
| 0. Foundations | Theme tokens (colour, type, spacing, radius); fix header contrast; label every tab; 16 sp minimum; Hindi first-run choice; remove the fixed splash wait; fix the freezes; log out cleanly on an expired token (401) | 1 week |
| 1. New order wizard | The 7 steps above, the measurement keypad with fractions, "same as last time", and splitting up `CreateOrderScreen` | 2–3 weeks |
| 2. Today, Orders, Customer | Home tiles, one-tap status, WhatsApp on Ready, the customer page, empty states | 1–2 weeks |
| 3. Login and polish | OTP login, voice input, more languages, motion and haptics, illustrations | 2 weeks |

## How we'll know it works
- Before Phase 1, watch 3–5 real tailors take an order on the current app, and time it.
- Repeat after each phase. The target: a new order in under 60 seconds, with no help, in Hindi.
- Track how many orders are started vs. finished, and how often people go back a step.
