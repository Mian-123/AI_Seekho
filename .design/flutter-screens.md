# Flutter Screens Wireframes & Architecture

## Mobile Wireframe Reference (390px Width)

### 1. Chat Home Screen (Primary Hub)
```text
+---------------------------------------+
|  AI Service Orchestrator          [=] |
+---------------------------------------+
|                                       |
|  [Agent: Hi! I can help you book a    |
|   plumber, electrician, or tutor.     |
|   What do you need today?]            |
|                                       |
|             [User: mujhey G-10 me     |
|              AC tech chahiye kal]     |
|                                       |
|  [Agent: Let me find the best tech    |
|   for you in G-10 for tomorrow...]    |
|                                       |
+---------------------------------------+
| + | Type a message...             [>] |
+---------------------------------------+
```

### 2. Agent Trace Screen (Progress & Reasoning)
```text
+---------------------------------------+
|  Booking Pipeline                 [X] |
+---------------------------------------+
|  PROGRESS: [====      ] 2/5           |
+---------------------------------------+
| [v] Intent Parsed (Teal)              |
|     Language: ur-Latn                 |
|     Service: AC Technician            |
|---------------------------------------|
| [Lottie] Discovery Running (Amber)    |
|     Geocoding 'G-10'...               |
|     Searching radius 10km...          |
|---------------------------------------|
| [ ] Ranking Providers (Grey)          |
|---------------------------------------|
| [ ] Finalizing Booking (Grey)         |
+---------------------------------------+
```

### 3. Booking Confirmation & Firestore Toggle
```text
+---------------------------------------+
|  Booking Confirmed!               [X] |
+---------------------------------------+
|  ID: BK-2026-00123                    |
|  Provider: Ahmed AC Repair            |
|  Time: Tomorrow, 10:00 AM             |
|                                       |
|  [ View in Google Maps ]              |
+---------------------------------------+
|  [ Hackathon DB Toggle ]              |
|  ( ) Before State   (*) After State   |
|                                       |
|  { "status": "CONFIRMED", ... }       |
+---------------------------------------+
```

## Component Hierarchy
- `App`
  - `ChatScreen`
    - `ChatList` -> `MessageBubble`
    - `ChatInputArea`
  - `AgentTraceOverlay` (BottomSheet)
    - `ProgressBar`
    - `AgentStepPanel` (Color-coded based on status)
  - `BookingConfirmationScreen`
    - `ProviderCard`
    - `MapWidget`
    - `FirestoreStateToggle`

## Socket.io Event -> UI State Mapping

| Socket Event | UI Action | State Change |
|--------------|-----------|--------------|
| `agent:start` | Activate corresponding step in ProgressBar | Status = running, Color = Amber |
| `agent:step` | Append reasoning to AgentStepPanel | Show Lottie thinking animation |
| `agent:complete` | Mark step complete, move to next | Status = success, Color = Teal |
| `agent:error` | Highlight step in red, show error text | Status = error, Color = Red |

## Animation Specs
- **Lottie**: Small pulsing brain or typing dots for `agent:step`.
- **Slide-in**: Recommended providers slide up from the bottom when Ranking completes.
- **Count-up**: The Booking ID letters display one by one (typewriter effect) on confirmation.
