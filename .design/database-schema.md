# Database Schema

## Full Firestore Collection Schemas

### 1. `users`
- `uid` (string, Document ID): Firebase Auth UID
- `name` (string)
- `phone` (string)
- `language_preference` (string): 'en', 'ur', or 'ur-Latn'
- `created_at` (timestamp)
- `last_active` (timestamp)

### 2. `providers`
- `provider_id` (string, Document ID)
- `name` (string)
- `phone` (string)
- `category` (string): e.g., 'plumber', 'electrician'
- `rating` (number): 1.0 to 5.0
- `reviews_count` (number)
- `base_price_pkr` (number)
- `is_available` (boolean)
- `location` (map):
  - `geopoint` (GeoPoint): Lat/Lng
  - `address` (string)
- `response_rate` (number): 0 to 100
- `joined_at` (timestamp)

### 3. `bookings`
- `booking_id` (string, Document ID): Format BK-YYYY-XXXXX
- `user_id` (string): Reference to users
- `provider_id` (string): Reference to providers
- `service_type` (string)
- `status` (string): 'PENDING', 'CONFIRMED', 'IN_PROGRESS', 'COMPLETED', 'CANCELLED'
- `scheduled_datetime` (timestamp)
- `location_address` (string)
- `location_coords` (GeoPoint)
- `total_estimated_pkr` (number)
- `created_at` (timestamp)
- `updated_at` (timestamp)

### 4. `agent_traces`
- `trace_id` (string, Document ID)
- `booking_id` (string)
- `agent_name` (string)
- `step_logs` (array of maps):
  - `timestamp` (timestamp)
  - `log` (string)
  - `duration_ms` (number)
- `created_at` (timestamp)

## Index Definitions
- **Providers Collection**: Composite Index on `category` (ASC) and `location.geopoint` (ASC). Required for geospatial discovery filtering.
- **Bookings Collection**: Composite Index on `user_id` (ASC) and `created_at` (DESC). Required for fetching user booking history.

## GeoPoint Usage
GeoQueries will utilize Firebase's `near` queries or geohash bounds if strictly implementing standard SDKs, but since we are using backend Node.js, we can fetch matching categories and calculate exact Haversine distance in memory if count < 100, or use a library like `geofire-common` to query by radius using geohashes. 

## Sample JSON Documents

**Provider (Pakistani Data):**
```json
{
  "provider_id": "PRV-1001",
  "name": "Ali Raza",
  "phone": "+923001234567",
  "category": "plumber",
  "rating": 4.8,
  "reviews_count": 124,
  "base_price_pkr": 1500,
  "is_available": true,
  "location": {
    "geopoint": { "_latitude": 33.6844, "_longitude": 73.0479 }, // G-10, Islamabad
    "address": "G-10 Markaz, Islamabad"
  },
  "response_rate": 95,
  "joined_at": "2025-01-15T10:00:00Z"
}
```

## Google Sheets Booking Log
**10-Column Structure per SRS §10.2**
1. `Booking ID` (BK-2026-00001)
2. `Timestamp` (ISO 8601)
3. `User Phone` (+923331112222)
4. `Provider Name` (Ahmed Electrician)
5. `Service Category` (electrician)
6. `Scheduled Time` (2026-05-20T18:00:00)
7. `Location Area` (DHA Phase 2, Lahore)
8. `Estimated Price (PKR)` (2500)
9. `Status` (CONFIRMED)
10. `AI Confidence Score` (0.92)
