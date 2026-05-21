## Overview
The Ranking Agent evaluates the shortlisted providers from the Discovery Agent and scores them based on multiple factors. It then selects the top candidates and determines the #1 recommended provider for the user.

## User Stories
- As a user, I want the system to recommend the absolute best provider based on a combination of rating, proximity, and availability.
- As a system, I want to clearly explain why a specific provider was recommended to build trust with the user.

## Functional Requirements (numbered, MoSCoW priority)
1. **[MUST]** Calculate a weighted score for each provider using the formula: `Availability (40%) + Rating (30%) + Distance (20%) + ResponseRate (10%)`.
2. **[MUST]** Normalize all scores to a 0-100 scale for fair comparison.
3. **[MUST]** Select and rank the Top 3 providers based on their normalized scores.
4. **[MUST]** Automatically designate the highest-scoring provider as the #1 recommendation.
5. **[MUST]** Generate a human-readable reasoning string for each provider (e.g., "Highly rated and only 2km away").
6. **[MUST]** Log the complete reasoning chain via Antigravity traces.

## Data Schemas (TypeScript interfaces)
```typescript
export interface RankedProvider {
  provider_id: string;
  name: string;
  normalized_score: number;
  breakdown: {
    availability_score: number;
    rating_score: number;
    distance_score: number;
    response_rate_score: number;
  };
  reasoning: string;
  is_top_recommendation: boolean;
}

export interface RankingResult {
  ranked_list: RankedProvider[]; // Length <= 3
}
```

## Antigravity Integration Notes
- The Ranking Agent logic can be heavily reliant on the LLM's analytical capabilities combined with strict math constraints, or hybrid via a tool.
- **Reasoning Chain Logging**: The Antigravity wrapper must stream the step-by-step scoring thought process (e.g., "Evaluating Provider A... Distance is 2km which gives high score...").

## Acceptance Criteria
- Given a list of 5 providers, the agent accurately applies the weighted formula and sorts them.
- Exactly 1 provider is marked as `is_top_recommendation`.
- Human-readable `reasoning` string is localized or simple enough to be translated on the client.

## Edge Cases & Error Handling
- **Missing Data**: If a provider lacks a `response_rate` or `rating` (e.g., new provider), impute a default average score to avoid penalizing them completely.
- **Tied Scores**: In case of a perfect score tie, use `Distance` as the ultimate tie-breaker.
