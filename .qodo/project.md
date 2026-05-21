Project Name AI Service Orchestrator — Informal Economy
Type Production mobile app + multi-agent AI backend
Challenge Hackathon Challenge 2 — Production-Ready System
Purpose Automate informal service booking (plumbers, AC techs,
tutors, beauticians, etc.) using a 5-agent AI pipeline
orchestrated by Google Antigravity
Priority Working Antigravity demo > UI polish. Judges see agents
first.

Technology Stack — DO NOT CHANGE
Mobile App Flutter 3.x (Dart) — Android + iOS single codebase
API Backend Node.js 20 LTS + Express.js 4 + TypeScript (strict mode)
AI Orchestration Google Antigravity (MANDATORY) — all 5 agents run inside
Antigravity
Primary LLM Gemini 1.5 Pro via Antigravity · Gemini 1.5 Flash for quick
agents
Database Firebase Firestore (NoSQL, real-time) + Google Sheets
(booking log)
Auth Firebase Auth (Google Sign-In + Phone OTP) + JWT (backend)
Notifications Firebase Cloud Messaging (FCM) + flutter_local_notifications
Maps Google Maps API + Google Places API + Geocoding API
Translation Google Cloud Translation API (for Urdu / Roman Urdu)
Real-time Socket.io — streaming agent trace to Flutter in real-time
State Mgmt Flutter: Riverpod · Backend: Node.js stateless (Cloud Run)
Deployment Google Cloud Run (backend) · Firebase Hosting (optional) ·
APK (app)

Project Folder Structure
ai-service-orchestrator/
├── backend/ # Node.js + TypeScript API server
│ ├── src/
│ │ ├── config/ # Firebase admin, env, db connections
│ │ ├── agents/ # Antigravity agent wrappers (5 files)
AI Service Orchestrator — Master Build Prompt
Hackathon Challenge 2 · v1.0.0 · 3
│ │ ├── routes/ # Express routes: auth, agent, providers, bookings
│ │ ├── middleware/ # auth.ts, rateLimiter.ts, errorHandler.ts
│ │ ├── services/ # firestore.ts, sheets.ts, maps.ts, fcm.ts
│ │ ├── models/ # TypeScript interfaces: Provider, Booking, Trace
│ │ └── utils/ # logger.ts, response.ts, validator.ts
├── mobile/ # Flutter app
│ ├── lib/
│ │ ├── core/ # constants, theme, routes, config
│ │ ├── features/ # auth, home, chat, agent, providers, booking, trace
│ │ ├── services/ # api_service.dart, firebase_service.dart
│ │ ├── models/ # provider.dart, booking.dart, agent_trace.dart
│ │ └── widgets/ # shared reusable components
├── .specs/ # Phase 1 output: requirement spec files
├── .design/ # Phase 2 output: architecture + design docs
├── mock-data/ # JSON seed files for Firestore (20 providers)
└── .env.example # ALL required env vars

Non-Negotiable Rules
• TypeScript strict mode everywhere in backend. No any types without explicit comment justification.
• Every API response must follow: { success: boolean, data: T | null, error: string | null }
• Every async function in backend: wrapped in try/catch. Global error middleware on Express.
• No hardcoded secrets. All keys in .env. Never commit .env files.
• All 5 agents MUST run inside Google Antigravity. No standalone Gemini calls bypassing Antigravity.
• Every agent step MUST be logged: agent name, timestamp, input, reasoning, output, duration_ms.
• Booking simulation MUST write to both Firestore AND Google Sheets — this is evaluated live.
• The Flutter app must stream agent reasoning in real-time using Socket.io — not after-the-fact.
• Mock data only. No real personal data. Provider names, phones, and reviews are all simulated.
• Rate limiting: 30 AI requests per IP per hour on agent endpoints.

Design Mandate — Flutter App
Primary Color #1ABC9C (emerald teal) — agent active states, primary
buttons
Secondary Color #2C3E50 (dark navy) — backgrounds, cards
Accent Color #F39C12 (amber) — warnings, ranking scores, urgency
badges
Success #27AE60 — confirmed bookings, provider available
Error #E74C3C — agent failure, unavailable
Surface Dark #1A252F — card backgrounds
Surface Mid #212F3D — screen backgrounds
Text Primary #ECF0F1 — main content text
AI Service Orchestrator — Master Build Prompt
Hackathon Challenge 2 · v1.0.0 · 4
Text Muted #7F8C8D — secondary labels, timestamps
Typography Poppins (headings) · Roboto (body) · Roboto Mono (agent
traces, IDs)
Aesthetic Material 3 dark theme. Teal/amber accents. Chat-first layout
(WhatsApp-familiar). Animated agent thinking indicators
(Lottie).

Port Assignments
Flutter App Device / Emulator (hot reload via flutter run)
Node.js API http://localhost:3000
Socket.io ws://localhost:3000 (same server, different namespace)
