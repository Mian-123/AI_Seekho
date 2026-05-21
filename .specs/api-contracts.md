## Overview
The API Contracts define the communication layer between the Flutter mobile application and the Node.js backend. It specifies the HTTP REST endpoints and the real-time Socket.io events.

## User Stories
- As a mobile developer, I need strictly typed API definitions so I can build accurate data models.
- As a system, I need a reliable real-time event schema to broadcast Antigravity traces to the frontend.

## Functional Requirements (numbered, MoSCoW priority)
1. **[MUST]** Document all endpoints from SRS §7.3.
2. **[MUST]** Define exact JSON request/response schemas for every endpoint.
3. **[MUST]** Ensure every response adheres to `{ success: boolean, data: T | null, error: string | null }`.
4. **[MUST]** Define Socket.io event schemas: `agent:start`, `agent:step`, `agent:complete`, `agent:error`.
5. **[MUST]** Detail the JWT authentication flow via Firebase Auth.
6. **[MUST]** Enforce text-only payloads (no multipart forms needed for this phase).

## Data Schemas (TypeScript interfaces)

### 1. HTTP Endpoints

**POST `/api/v1/orchestrate`**
*Initiates the 5-agent pipeline.*
```typescript
// Request
interface OrchestrateRequest {
  user_input: string;
  user_location?: GeoCoordinates;
}

// Response
interface BaseResponse<T> {
  success: boolean;
  data: T | null;
  error: string | null;
}
```

**GET `/api/v1/bookings`**
*Fetches user booking history.*
```typescript
// Request: Authenticated via JWT Bearer Token

// Response
interface BookingListResponse extends BaseResponse<BookingDocument[]> {}
```

### 2. Socket.io Events

```typescript
// Emitted by backend
interface AgentStartEvent {
  agent_id: string;
  agent_name: string; // e.g., "intent-agent"
  timestamp: string;
}

interface AgentStepEvent {
  agent_id: string;
  step_description: string;
  reasoning: string;
}

interface AgentCompleteEvent {
  agent_id: string;
  result_summary: string;
}

interface AgentErrorEvent {
  agent_id: string;
  error_message: string;
}
```

## Antigravity Integration Notes
- The `/api/v1/orchestrate` endpoint acts as the trigger for the Antigravity session.
- As Antigravity yields execution steps, the Node.js wrapper converts them into `agent:step` events and broadcasts them over the Socket.io namespace.

## Acceptance Criteria
- API definitions clearly enforce strict TypeScript schemas.
- The JWT auth flow explicitly mentions token extraction from the `Authorization: Bearer <token>` header and verification via Firebase Admin SDK.

## Edge Cases & Error Handling
- **Rate Limiting**: Requests exceeding 30 per IP per hour return `429 Too Many Requests` with a structured `BaseResponse`.
- **Invalid Auth**: Missing or expired JWT returns `401 Unauthorized`.
