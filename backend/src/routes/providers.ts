import { Router } from 'express';
import { db } from '../config/firebase';
import { geocodeAddress } from '../services/googleMaps';
import { getProvidersByCategory } from '../services/firestore';
import { success, failure } from '../utils/response';

const router = Router();

router.get('/', async (req, res) => {
  try {
    const { category, available } = req.query;
    let query: any = db.collection('providers');
    if (category) query = query.where('category', '==', category);
    if (available === 'true') query = query.where('is_available', '==', true);
    
    const snapshot = await query.get();
    const providers: any[] = [];
    snapshot.forEach((doc: any) => providers.push(doc.data()));
    res.json(success(providers));
  } catch (err: any) {
    res.status(500).json(failure(err.message));
  }
});

router.get('/:id', async (req, res) => {
  try {
    const doc = await db.collection('providers').doc(req.params.id).get();
    if (!doc.exists) return res.status(404).json(failure('Not found'));
    res.json(success(doc.data()));
  } catch (err: any) {
    res.status(500).json(failure(err.message));
  }
});

router.post('/search', async (req, res) => {
  try {
    const { service_type, location_text, radius_km = 10 } = req.body;
    const coords = await geocodeAddress(location_text);
    if (!coords) return res.status(400).json(failure('Invalid location'));
    
    const providers = await getProvidersByCategory(service_type, coords, radius_km);
    res.json(success(providers));
  } catch (err: any) {
    res.status(500).json(failure(err.message));
  }
});

export default router;
