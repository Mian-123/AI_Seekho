# Mock Data Seed

## Sample JSON for Mock Providers

```json
[
  {
    "provider_id": "PRV-1001",
    "name": "Ali AC Services",
    "phone": "+923001111111",
    "category": "ac_tech",
    "rating": 4.8,
    "reviews_count": 142,
    "base_price_pkr": 2500,
    "is_available": true,
    "location": {
      "geopoint": { "_latitude": 33.6844, "_longitude": 73.0479 },
      "address": "G-10 Markaz, Islamabad"
    },
    "response_rate": 98,
    "joined_at": "2025-01-10T00:00:00Z"
  },
  {
    "provider_id": "PRV-1002",
    "name": "Ahmed Plumbers",
    "phone": "+923332222222",
    "category": "plumber",
    "rating": 4.2,
    "reviews_count": 56,
    "base_price_pkr": 1000,
    "is_available": true,
    "location": {
      "geopoint": { "_latitude": 31.4810, "_longitude": 74.3030 },
      "address": "Model Town, Lahore"
    },
    "response_rate": 85,
    "joined_at": "2025-03-22T00:00:00Z"
  },
  {
    "provider_id": "PRV-1003",
    "name": "Fatima Salon at Home",
    "phone": "+923453333333",
    "category": "beautician",
    "rating": 5.0,
    "reviews_count": 210,
    "base_price_pkr": 3000,
    "is_available": false,
    "location": {
      "geopoint": { "_latitude": 33.5415, "_longitude": 73.0921 },
      "address": "Bahria Town Phase 7, Rawalpindi"
    },
    "response_rate": 100,
    "joined_at": "2024-11-05T00:00:00Z"
  }
]
```
*(Note: Complete seed file will contain 20 items covering plumbers, electricians, tutors, beauticians, etc. across DHA, G-13, Bahria Town).*

## Sample Bookings for Demo Playback
```json
[
  {
    "booking_id": "BK-2026-00001",
    "user_id": "USR-999",
    "provider_id": "PRV-1001",
    "service_type": "ac_tech",
    "status": "COMPLETED",
    "scheduled_datetime": "2026-05-18T14:00:00Z",
    "location_address": "G-10/4, Islamabad",
    "total_estimated_pkr": 2500,
    "created_at": "2026-05-17T10:00:00Z"
  }
]
```

## Firestore Seed Script Reference
Phase 3 will implement `backend/src/scripts/seedFirestore.ts`.
This script will:
1. Initialize Firebase Admin SDK.
2. Delete existing test collections.
3. Batch write the 20 provider documents.
4. Batch write 3 historical bookings.
5. Log success to the console to confirm readiness for the Hackathon demo.
