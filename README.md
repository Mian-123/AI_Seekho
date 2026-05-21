# AI Service Orchestrator

## Overview
The AI Service Orchestrator is a production-ready mobile app and multi-agent AI backend built for the Informal Economy. Developed for Hackathon Challenge 2, this project automates the booking of informal services (plumbers, AC techs, tutors, etc.) using a sophisticated 5-agent AI pipeline orchestrated by Google Antigravity.

## Architecture Diagram
```text
+-----------------------------------------------------------------------------------+
|                                  [ Layer 7: Mobile App ]                          |
|  +----------------------+ +-----------------------+ +--------------------------+  |
|  |     Chat UI          | |   Agent Trace View    | |    Maps / Location     |  |
|  +----------------------+ +-----------------------+ +--------------------------+  |
+-----------------------------------------------------------------------------------+
                                         | ^ (HTTP / WebSockets)
+-----------------------------------------------------------------------------------+
|                              [ Layer 6: API Gateway ]                             |
|                 +--------------------+ +--------------------+                     |
|                 | Express.js REST    | | Socket.io Server   |                     |
|                 +--------------------+ +--------------------+                     |
+-----------------------------------------------------------------------------------+
                                         | ^
+-----------------------------------------------------------------------------------+
|                            [ Layer 5: Orchestration ]                             |
|                        Node.js Controller & Middleware                            |
+-----------------------------------------------------------------------------------+
                                         | ^
+-----------------------------------------------------------------------------------+
|                         [ Layer 4: AI Agent Pipeline ]                            |
|                            (Google Antigravity)                                   |
|  +--------+   +-----------+   +---------+   +---------+   +-----------+           |
|  | Intent |-->| Discovery |-->| Ranking |-->| Booking |-->| Follow-Up |           |
|  +--------+   +-----------+   +---------+   +---------+   +-----------+           |
+-----------------------------------------------------------------------------------+
                                         | ^
+-----------------------------------------------------------------------------------+
|                           [ Layer 3: External Services ]                          |
|   +-------------------+  +------------------+  +--------------------------+       |
|   | Google Translate  |  | Google Maps APIs |  | Firebase Cloud Messaging |       |
|   +-------------------+  +------------------+  +--------------------------+       |
+-----------------------------------------------------------------------------------+
                                         | ^
+-----------------------------------------------------------------------------------+
|                              [ Layer 2: Data Access ]                             |
|                        Firestore SDK, Google Sheets API                           |
+-----------------------------------------------------------------------------------+
                                         | ^
+-----------------------------------------------------------------------------------+
|                               [ Layer 1: Storage ]                                |
|                  +---------------------+  +---------------------+                 |
|                  | Firebase Firestore  |  |    Google Sheets    |                 |
|                  +---------------------+  +---------------------+                 |
+-----------------------------------------------------------------------------------+
```

## Setup Instructions
1. **Clone the repository:**
   `git clone <repo-url> && cd ai-orchestrator`
2. **Setup Environment Variables:**
   Copy `.env.example` to `.env` in the root and fill in your API keys (Google AI, Firebase, Maps).
3. **Seed Mock Data:**
   `cd mock-data && npx ts-node seed.ts` to populate Firestore with 20 mock providers.
4. **Run Backend:**
   `cd backend && npm install && npx ts-node-dev src/server.ts`
5. **Run Mobile App:**
   `cd mobile && flutter pub get && flutter run`

## Google Antigravity Integration
The system leverages Google Antigravity as the core orchestration layer to manage the lifecycle of 5 specialized AI agents. Antigravity manages the state, passes context between agents securely, and streams the "reasoning traces" to the frontend via Socket.io. Judges can view exactly how each decision is made transparently.

## Agent Pipeline Explanation
1. **Intent Agent:** Normalizes multilingual text (English/Urdu/Roman Urdu) and extracts structured booking intent.
2. **Discovery Agent:** Geocodes locations and queries Firestore for available providers within a configurable radius.
3. **Ranking Agent:** Scores providers based on a weighted mathematical formula (Availability, Rating, Distance, Response Rate) and picks the top recommendation.
4. **Booking Agent:** Checks slot availability, creates the booking in Firestore, appends to Google Sheets, and triggers notifications.
5. **Follow-Up Agent:** Schedules lifecycle notifications (cron jobs) and logs them to the database.

## APK Download
[Download Latest APK Release Here](#) 

*(Insert QR Code image here)*

## Screenshots
*(Insert Screenshots of Home, Processing, and Confirmation screens here)*
