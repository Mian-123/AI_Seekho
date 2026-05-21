## Overview
The Follow-up Agent handles asynchronous lifecycle events for the booking. It manages a schedule of notifications that guide the user and provider from confirmation to task completion and rating.

## User Stories
- As a user, I want reminders before the provider arrives and updates when they are on their way.
- As a system, I want to automatically prompt users to rate the service once it's completed.
- As a judge (Hackathon), I want to simulate all future notifications immediately to verify the logic.

## Functional Requirements (numbered, MoSCoW priority)
1. **[MUST]** Manage 5 specific notification events: 
   - Immediate confirmation
   - T-1hr reminder
   - Provider en-route
   - Completion check
   - Rating prompt
2. **[MUST]** Store in-app notifications in Firestore and dispatch FCM pushes.
3. **[MUST]** Utilize `node-cron` on the backend for scheduling future notifications.
4. **[MUST]** Integrate `flutter_local_notifications` on the device for local display.
5. **[MUST]** Implement a "Hackathon Simulation Mode" that fires all 5 events immediately in sequence but with future timestamps displayed.

## Data Schemas (TypeScript interfaces)
```typescript
export interface NotificationEvent {
  id: string;
  booking_id: string;
  user_id: string;
  type: 'CONFIRMATION' | 'REMINDER' | 'EN_ROUTE' | 'COMPLETION' | 'RATING';
  title: string;
  body: string;
  scheduled_for: string; // ISO Datetime
  status: 'PENDING' | 'SENT' | 'FAILED';
}
```

## Antigravity Integration Notes
- This agent acts as a daemon or is triggered by scheduled chron tasks. It can use LLM capabilities to dynamically generate the notification copy based on the specific context of the booking (e.g., dynamically translating the reminder to Urdu).
- Expose a `trigger_simulation_mode(booking_id)` tool for the hackathon showcase.

## Acceptance Criteria
- In standard mode, notifications are correctly scheduled via node-cron and trigger at the expected T-times.
- In Simulation Mode, all 5 notifications arrive within a minute, visibly containing correct localized text and mock future timestamps.
- Firestore effectively logs every notification's status.

## Edge Cases & Error Handling
- **Cancellation**: If a booking is cancelled, all pending `node-cron` jobs and Firestore notification documents must be purged or marked 'CANCELLED'.
- **FCM Delivery Failure**: Log failure to Firestore and retry once.
