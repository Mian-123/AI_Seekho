# Demo Script

## DEMO REQUEST 1 (English)
**User Input:** "I need an AC technician in G-13 tomorrow morning"
**Expected Output:** 
- Agent successfully geocodes G-13.
- Discovers 'Ali AC Services'.
- Score calculates to ~0.91.
- Booking generated as `BK-2026-XXXXX`.

## DEMO REQUEST 2 (Roman Urdu)
**User Input:** "Mujhe aaj shaam G-10 mein bijli ka mistri chahiye"
**Expected Output:**
- Language detected as `roman_urdu`.
- Service mapped to `Electrician`.
- Datetime mapped to `today evening`.

## DEMO REQUEST 3 (Urdu)
**User Input:** "چاہیے پلمبر میں تیرہ جی صبح کل"
**Expected Output:**
- Language detected as `urdu`.
- Service mapped to `Plumber`.
- Location identified as `G-13`.

---

## TALKING POINTS PER SCREEN

- **Home Screen:** "Familiar WhatsApp-style input — zero learning curve for users"
- **Agent Progress Screen:** "Each of the 5 Antigravity agents processes in real-time. You can see the AI thinking."
- **Intent Card:** "Extracted structured data from natural language, seamlessly supporting Urdu and Roman Urdu."
- **Ranking Card:** "Mathematical scoring formula with transparent reasoning. No black-box decisions."
- **Booking Card:** "Database state changed live — Firestore + Google Sheets updated instantly."
- **Trace Screen:** "Full audit trail of every agent decision, visible to admins and developers."

---

## FALLBACK PLAN (If internet is slow)
1. Pre-load the agent trace from a saved JSON response locally.
2. Show the Firebase Console screenshot with the confirmed booking document.
3. Show the Google Sheets screenshot with the populated row (10 columns).
