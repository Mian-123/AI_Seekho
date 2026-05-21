## Overview
The Flutter App is the primary client interface for the AI Service Orchestrator. It presents a chat-first, WhatsApp-familiar UI that streams the reasoning and actions of the 5-agent backend pipeline in real time.

## User Stories
- As a user, I want a chat interface to request services so it feels natural and conversational.
- As a user, I want to see exactly what the AI is thinking via a progress bar and trace streaming.
- As a hackathon judge, I want to clearly view the before/after state of Firestore to verify the backend integration.

## Functional Requirements (numbered, MoSCoW priority)
1. **[MUST]** Implement all 13 screens defined in SRS §9.1.
2. **[MUST]** Develop a chat-first home screen serving as the primary interaction hub.
3. **[MUST]** Connect to Socket.io to receive and render real-time agent trace streaming.
4. **[MUST]** Display a 5-step progress bar corresponding to the 5 agents (Intent -> Discovery -> Ranking -> Booking -> Follow-up).
5. **[MUST]** Use color-coded agent panels (e.g., Teal for active, Amber for warnings) and animated Lottie indicators.
6. **[MUST]** Include a "Before/After Firestore State" toggle on the booking confirmation screen.
7. **[MUST]** Show a language auto-detection badge when input is parsed.
8. **[MUST]** Integrate a Google Maps view to show provider locations.
9. **[SHOULD]** Provide a booking history screen with a status timeline.

## Data Schemas (TypeScript interfaces)
*(Mapped to Dart models on the client)*
```dart
class AgentTrace {
  final String agentName;
  final String status; // 'running' | 'success' | 'error'
  final String traceLog;
  final DateTime timestamp;
}
```

## Antigravity Integration Notes
- The Flutter app does not communicate with Antigravity directly. It listens to the Node.js backend via Socket.io.
- Traces emitted by Antigravity on the backend must be immediately broadcasted to the Flutter client so the UI can update the color-coded panels dynamically.

## Acceptance Criteria
- All 13 screens navigate smoothly without errors.
- Submitting a chat message immediately triggers the 5-step progress bar and starts Socket.io trace streaming.
- The UI strictly adheres to the Material 3 dark theme with Teal/Amber accents.
- The Before/After toggle accurately reflects the Firestore document creation.

## Edge Cases & Error Handling
- **Socket Disconnection**: App must show an offline banner and attempt to reconnect. If a booking is in progress, poll the HTTP status endpoint.
- **Agent Failure**: If an agent fails (e.g., Ranking Agent error), the UI must highlight that step in Error (#E74C3C) and display the error trace.
