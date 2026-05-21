import { db } from '../config/firebase';

export const getProvidersByCategory = async (category: string, coordinates: { lat: number, lng: number }, radiusKm: number) => {
  const snapshot = await db.collection('providers')
    .where('category', '==', category)
    .where('is_available', '==', true)
    .get();
  
  const providers: any[] = [];
  snapshot.forEach((doc: any) => {
    const data = doc.data();
    // In memory distance calculation (Haversine)
    if (data.location && data.location.geopoint) {
      const pLat = data.location.geopoint.latitude;
      const pLng = data.location.geopoint.longitude;
      const R = 6371; // km
      const dLat = (pLat - coordinates.lat) * Math.PI / 180;
      const dLng = (pLng - coordinates.lng) * Math.PI / 180;
      const a = Math.sin(dLat/2) * Math.sin(dLat/2) +
                Math.cos(coordinates.lat * Math.PI / 180) * Math.cos(pLat * Math.PI / 180) *
                Math.sin(dLng/2) * Math.sin(dLng/2);
      const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1-a));
      const distance = R * c;
      if (distance <= radiusKm) {
        providers.push({ ...data, distance_km: distance });
      }
    }
  });
  return providers;
};

export const getProviderById = async (id: string) => {
  const doc = await db.collection('providers').doc(id).get();
  return doc.exists ? doc.data() : null;
};

export const createBooking = async (data: any) => {
  await db.collection('bookings').doc(data.booking_id).set({
    ...data,
    created_at: new Date().toISOString(),
    updated_at: new Date().toISOString()
  });
  return data;
};

export const getBookingById = async (id: string) => {
  const doc = await db.collection('bookings').doc(id).get();
  return doc.exists ? doc.data() : null;
};

export const updateBookingStatus = async (id: string, status: string) => {
  await db.collection('bookings').doc(id).update({
    status,
    updated_at: new Date().toISOString()
  });
};

export const saveAgentTrace = async (trace: any) => {
  const docRef = db.collection('agent_traces').doc();
  await docRef.set({ ...trace, trace_id: docRef.id, created_at: new Date().toISOString() });
  return docRef.id;
};

export const getUserBookings = async (userId: string) => {
  const snapshot = await db.collection('bookings')
    .where('user_id', '==', userId)
    .orderBy('created_at', 'desc')
    .get();
  const bookings: any[] = [];
  snapshot.forEach((doc: any) => bookings.push(doc.data()));
  return bookings;
};
