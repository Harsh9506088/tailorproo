# Product

<!-- impeccable:product-schema 1 -->

## Platform

android

## Users

- **Shop owner (primary).** Runs a small tailoring shop in India. Takes orders and measurements at the counter, often with the customer standing in front of them, phone in one hand. Hindi-first, reads little, uses WhatsApp daily but avoids complicated apps.
- **Helpers and karigars.** Open the app to see what to stitch, which order is urgent, and to mark work as done.

## Product Purpose

TailorPro runs a tailor shop from one phone: customers, their measurements, orders from booking to hand-over, and the money taken and still owed. Success is a tailor who stops using the notebook: every order is in the app, nothing is lost, and the shop gets paid what it's owed.

## Positioning

All three together, as one package:
1. **Never lose a measurement.** Every customer's sizes are kept and reused ("same as last time").
2. **Customers get WhatsApp updates.** Booking, ready, payment and delivery messages make a small shop look professional.
3. **The simplest app, in Hindi.** Simple enough for a tailor who avoids apps.

## Operating Context

- A busy shop: noise, bright light, one free hand, a customer waiting.
- Budget Android phones, small screens, patchy mobile data.
- Measurements in inches with quarters (38½, 15¼); money in rupees.
- Orders move New → Stitching → Ready → Handed over; urgent orders exist; balance is collected at hand-over.
- Customers are reached by phone call and WhatsApp.

## Capabilities and Constraints

- Flutter app, Android first; backend API at `tailorpro.irajcore.com`.
- Languages: Hindi and English, chosen on first launch; Hindi is the main audience.
- Shipped: Today home, 7-step new-order wizard, quick order from a photo of the paper slip, one-tap order status, customers with call and WhatsApp, measurement templates per garment, starter garments for new shops.
- Planned: phone-code (OTP) login instead of passwords; automatic WhatsApp messages through Zoho (templates awaiting approval).
- Undecided: pricing/subscription for shops.

## Brand Commitments

- Name: **TailorPro**.
- Logo: the gold scissors "TP" mark (`assets/appicon/appicon.png`, `assets/mobapplogo.png`). Must stay.
- Colours, typography and everything else may be redesigned.

## Evidence on Hand

- No customers, testimonials or usage numbers yet (pre-launch). Do not invent any.
- Real UI strings in English and Hindi: `lib/l10n/app_en.arb`, `lib/l10n/app_hi.arb`.

## Product Principles

1. **One screen, one job, one obvious next step.** Big targets, no hidden actions.
2. **Pictures and words together, Hindi first.** Never an icon or English word alone where a tailor must act.
3. **Type as little as possible.** Keypads, quick choices, photos and "same as last time" over forms.
4. **Money is always clear.** What's owed is visible wherever an order or customer appears.
5. **Calm and trustworthy.** It should feel like a well-kept shop ledger, not a busy app.

## Accessibility & Inclusion

- Low literacy: short words, icons with labels, numbers large.
- Text at least 16 sp for reading, respects the phone's font size; high contrast for bright shops.
- Touch targets at least 48 dp, main actions 56 dp or more.
