import axios from 'axios';

export const geocodeAddress = async (address: string) => {
  try {
    const response = await axios.get('https://maps.googleapis.com/maps/api/geocode/json', {
      params: {
        address,
        key: process.env.GOOGLE_MAPS_API_KEY
      }
    });
    const results = response.data.results;
    if (results && results.length > 0) {
      return results[0].geometry.location; // { lat, lng }
    }
    return null;
  } catch (error) {
    console.error('Geocoding error', error);
    return null;
  }
};

export const calculateDistances = async (origin: {lat: number, lng: number}, destinations: {lat: number, lng: number}[]) => {
  // Simple haversine fallback as implemented in firestore service or could use Matrix API.
  // We'll use Haversine here for simplicity in hackathon.
  return destinations.map(dest => {
    const R = 6371; // km
    const dLat = (dest.lat - origin.lat) * Math.PI / 180;
    const dLng = (dest.lng - origin.lng) * Math.PI / 180;
    const a = Math.sin(dLat/2) * Math.sin(dLat/2) +
              Math.cos(origin.lat * Math.PI / 180) * Math.cos(dest.lat * Math.PI / 180) *
              Math.sin(dLng/2) * Math.sin(dLng/2);
    const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1-a));
    return R * c;
  });
};
