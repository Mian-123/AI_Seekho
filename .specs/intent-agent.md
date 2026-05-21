## Overview
The Intent Agent is the first step in the AI Service Orchestrator pipeline. It is responsible for parsing user input in multiple languages (English, Urdu, Roman Urdu), normalizing the text, and extracting the structured booking intent to feed into downstream agents.

## User Stories
- As a user, I want to type my request in English, Urdu, or Roman Urdu so that I can use the app naturally.
- As a system, I want to understand relative time phrases like "kal" or "aaj shaam" to accurately determine the preferred datetime.
- As a user, I want the system to ask for clarification if my request is too vague, ensuring accurate service booking.

## Functional Requirements (numbered, MoSCoW priority)
1. **[MUST]** Support multi-language input across English, Urdu, and Roman Urdu.
2. **[MUST]** Integrate with Google Translate API for text normalization to English when processing intent.
3. **[MUST]** Extract core intent fields: `service_type`, `location_text`, `preferred_datetime`, `urgency_level`, `language_detected`, and `confidence_score`.
4. **[MUST]** Implement a clarification flow triggered when `confidence_score` < 0.6.
5. **[SHOULD]** Handle relative time expressions (e.g., "kal" = tomorrow, "aaj shaam" = today evening).

## Data Schemas (TypeScript interfaces)
```typescript
export interface IntentExtraction {
  service_type: string;
  location_text: string | null;
  preferred_datetime: string | null; // ISO 8601 or relative string mapped to ISO
  urgency_level: 'low' | 'medium' | 'high' | 'critical';
  language_detected: 'en' | 'ur' | 'ur-Latn';
  confidence_score: number; // 0.0 to 1.0
  clarification_needed: boolean;
  clarification_prompt?: string;
}
```

## Antigravity Integration Notes
- The agent should be powered by Google Antigravity using Gemini 1.5 Pro.
- **Prompt Design**: System prompt must define the expected languages, provide examples of Roman Urdu ("kal", "aaj shaam"), and strictly enforce JSON output matching the `IntentExtraction` interface. It should also instruct the model on how to evaluate the confidence score based on missing required fields (e.g., if location is missing, confidence drops).

## Acceptance Criteria
- Agent successfully parses "mujhey kal shaam model town me plumber chahiye" into a JSON object with `service_type`="plumber", `location_text`="model town", relative time mapped to tomorrow evening.
- Requests with confidence < 0.6 return a `clarification_prompt` in the originally detected language.
- All extracted datetime values are properly formatted.

## Edge Cases & Error Handling
- **Ambiguous Service**: User says "fix my thing". Agent should assign low confidence and generate a clarification prompt.
- **Missing Location**: If location is omitted, lower confidence score unless default location is known, prompting user.
- **Translation API Failure**: Fallback to pure LLM context understanding for Roman Urdu / Urdu.
