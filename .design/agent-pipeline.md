# Agent Pipeline

## Detailed Antigravity Workflow Diagram

```text
User Input -> [ Node.js API Orchestrator ]
                     |
                     v
+---------------------------------------------------+
| 1. Intent Agent                                   |
| Translates Urdu/Roman Urdu -> English.            |
| Extracts: service, time, location, urgency.       |
| Output: IntentExtraction JSON                     |
+---------------------------------------------------+
                     | (JSON)
                     v
+---------------------------------------------------+
| 2. Discovery Agent                                |
| Geocodes location.                                |
| Queries Firestore for providers via GeoPoint.     |
| Filters category & availability.                  |
| Output: List of valid providers with distances.   |
+---------------------------------------------------+
                     | (List<Provider>)
                     v
+---------------------------------------------------+
| 3. Ranking Agent                                  |
| Calculates formula (Rating/Avail/Dist/Resp).      |
| Normalizes scores & picks Top 1.                  |
| Generates human-readable reasoning.               |
| Output: RankedProvider list.                      |
+---------------------------------------------------+
                     | (Top Provider ID)
                     v
+---------------------------------------------------+
| 4. Booking Agent                                  |
| Checks slot collision in Firestore.               |
| Creates Booking document (CONFIRMED).             |
| Appends to Google Sheets.                         |
| Output: BookingResult JSON.                       |
+---------------------------------------------------+
                     | (Booking ID)
                     v
+---------------------------------------------------+
| 5. Follow-up Agent                                |
| Schedules node-cron tasks.                        |
| Inserts push notification records.                |
| Triggers instant simulation if Hackathon Mode ON. |
| Output: Scheduling confirmation.                  |
+---------------------------------------------------+
```

## Antigravity Configuration

**Execution Strategy:**
Sequential execution. Each agent depends strictly on the output of the previous agent.

**Error Propagation:**
If any agent fails or returns confidence < threshold, the Node.js Orchestrator catches the error, halts the pipeline, emits an `agent:error` event via Socket.io, and returns a graceful HTTP error to the client. The UI then prompts the user for clarification.

### Agent Details

**1. Intent Agent**
- **Tools**: `translate_text`, `get_current_datetime`
- **I/O Schema**: String In -> `IntentExtraction` JSON Out
- **Inter-agent Message**: Passes exact `IntentExtraction` to Discovery.

**2. Discovery Agent**
- **Tools**: `geocode_address`, `search_firestore_providers`
- **I/O Schema**: `IntentExtraction` In -> `DiscoveryResult` JSON Out

**3. Ranking Agent**
- **Tools**: None (Math and Logic handled by LLM Prompting)
- **I/O Schema**: `DiscoveryResult` In -> `RankingResult` JSON Out

**4. Booking Agent**
- **Tools**: `verify_provider_slot`, `create_firestore_booking`, `append_sheets_row`, `send_fcm`
- **I/O Schema**: (`IntentExtraction`, `TopProvider`) In -> `BookingResult` JSON Out

**5. Follow-up Agent**
- **Tools**: `schedule_cron_job`, `write_notification_record`
- **I/O Schema**: `BookingResult` In -> Status String Out
