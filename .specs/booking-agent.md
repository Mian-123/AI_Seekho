## Overview
The Booking Agent finalizes the transaction by securing the selected provider, updating the database state, recording the transaction in Google Sheets, and notifying the provider.

## User Stories
- As a user, I want my booking to be officially confirmed and recorded so that I know the service is scheduled.
- As a provider, I want to receive a notification immediately when a user books my service.
- As an admin, I want all bookings logged centrally in Google Sheets for auditing.

## Functional Requirements (numbered, MoSCoW priority)
1. **[MUST]** Check slot availability in Firestore for the preferred datetime to prevent double-booking.
2. **[MUST]** Create a booking document in Firestore with `status=CONFIRMED`.
3. **[MUST]** Generate a unique booking ID using the format `BK-{YEAR}-{5-digit}` (e.g., BK-2026-00123).
4. **[MUST]** Append a new row to Google Sheets containing 10 columns (per SRS §10.2).
5. **[MUST]** Trigger an FCM notification to the selected provider.
6. **[MUST]** Generate a localized confirmation message for the user.
7. **[MUST]** Demonstrate before/after state capabilities during the flow.

## Data Schemas (TypeScript interfaces)
```typescript
export interface BookingDocument {
  booking_id: string;
  user_id: string;
  provider_id: string;
  service_type: string;
  datetime: string;
  location: string;
  status: 'CONFIRMED' | 'CANCELLED' | 'COMPLETED';
  created_at: string;
}

export interface BookingResult {
  success: boolean;
  booking: BookingDocument;
  confirmation_message: string;
}
```

## Antigravity Integration Notes
- **Tool Definitions**:
  - `check_slot_availability(provider_id: string, datetime: string)`
  - `create_firestore_booking(booking_data: object)`
  - `append_google_sheet_row(row_data: array)`
  - `trigger_fcm_notification(provider_id: string, message: string)`
- The agent orchestrates these tool calls sequentially.

## Acceptance Criteria
- A valid `BK-YYYY-XXXXX` ID is generated.
- Firestore successfully creates the booking document.
- Google Sheets receives a 10-column row append.
- The agent returns a user-friendly confirmation message upon success.

## Edge Cases & Error Handling
- **Slot Unavailable**: If the check fails (provider was booked in the last few seconds), the agent must gracefully handle it by falling back to the next ranked provider or asking the user.
- **Sheets API Failure**: Booking should still succeed in Firestore even if the Sheets append fails, queueing the Sheets append for a retry.
