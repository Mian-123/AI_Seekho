## Overview
The Discovery Agent matches the structured intent against available service providers in the Firestore database. It handles geospatial queries, category filtering, and returns a shortlist of relevant providers within the user's vicinity.

## User Stories
- As a user, I want to find service providers near my specified location so that they can reach me quickly.
- As a user, I want to only see providers that match the exact category of service I requested.
- As a system, I want to dynamically expand the search radius if no providers are found nearby.

## Functional Requirements (numbered, MoSCoW priority)
1. **[MUST]** Translate `location_text` to geographic coordinates using Google Geocoding API.
2. **[MUST]** Query Firestore using `GeoPoint` to find providers near the user coordinates.
3. **[MUST]** Filter providers based on exact `category` match (derived from `service_type`).
4. **[MUST]** Filter out providers who are currently not available (`is_available: false`).
5. **[MUST]** Use a configurable search radius: default to 10km, fallback to 25km if insufficient providers are found.
6. **[MUST]** Output a shortlisted list of 3-10 providers including their calculated distances.

## Data Schemas (TypeScript interfaces)
```typescript
export interface GeoCoordinates {
  latitude: number;
  longitude: number;
}

export interface ProviderSchema {
  id: string;
  name: string;
  category: string;
  location: {
    geopoint: FirebaseFirestore.GeoPoint;
    address: string;
  };
  is_available: boolean;
  rating: number;
  response_rate: number;
}

export interface DiscoveryResult {
  providers: Array<ProviderSchema & { distance_km: number }>;
  radius_used_km: number;
  center_coordinates: GeoCoordinates;
}
```

## Antigravity Integration Notes
- **Tool Definitions**: Create an Antigravity tool `geocode_location(text: string)` that calls the Geocoding API.
- Create an Antigravity tool `search_nearby_providers(lat: number, lng: number, category: string, radius_km: number)` that performs the Firestore GeoPoint queries.
- The agent uses these tools sequentially to compile the DiscoveryResult.

## Acceptance Criteria
- Agent correctly resolves a text address to coordinates.
- Agent successfully queries Firestore and returns at least 3 providers within the 10km radius (or expands to 25km).
- All returned providers have matching categories and `is_available === true`.

## Edge Cases & Error Handling
- **Geocoding Failure**: Text is too vague or API fails. System should prompt for a more specific address.
- **Zero Providers Found**: Even at 25km radius, no providers are available. Agent must return a gracefully formatted error or zero-state result.
