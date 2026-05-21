import { Router } from 'express';
import axios from 'axios';
import { success, failure } from '../utils/response';

const router = Router();
const MAPS_KEY = process.env.GOOGLE_MAPS_API_KEY!;

// Proxy for Places Autocomplete — avoids CORS from Flutter Web
router.get('/autocomplete', async (req, res) => {
  try {
    const { input } = req.query;
    if (!input || typeof input !== 'string') {
      return res.status(400).json(failure('input query param required'));
    }
    const response = await axios.get(
      'https://maps.googleapis.com/maps/api/place/autocomplete/json',
      {
        params: {
          input,
          key: MAPS_KEY,
          components: 'country:pk',
          language: 'en',
        },
      }
    );
    res.json(success(response.data.predictions ?? []));
  } catch (err: any) {
    res.status(500).json(failure(err.message));
  }
});

// Proxy for Place Details (get lat/lng from place_id)
router.get('/place-details', async (req, res) => {
  try {
    const { place_id } = req.query;
    if (!place_id) return res.status(400).json(failure('place_id required'));
    const response = await axios.get(
      'https://maps.googleapis.com/maps/api/place/details/json',
      {
        params: {
          place_id,
          key: MAPS_KEY,
          fields: 'geometry,formatted_address',
        },
      }
    );
    const result = response.data.result;
    res.json(success({
      address: result.formatted_address,
      lat: result.geometry.location.lat,
      lng: result.geometry.location.lng,
    }));
  } catch (err: any) {
    res.status(500).json(failure(err.message));
  }
});

// Reverse geocode: lat/lng → address
router.get('/reverse-geocode', async (req, res) => {
  try {
    const { lat, lng } = req.query;
    if (!lat || !lng) return res.status(400).json(failure('lat and lng required'));
    const response = await axios.get(
      'https://maps.googleapis.com/maps/api/geocode/json',
      {
        params: { latlng: `${lat},${lng}`, key: MAPS_KEY, language: 'en' },
      }
    );
    const results = response.data.results;
    if (!results || results.length === 0) {
      return res.status(404).json(failure('No address found'));
    }
    res.json(success({ address: results[0].formatted_address }));
  } catch (err: any) {
    res.status(500).json(failure(err.message));
  }
});

export default router;
