import * as admin from 'firebase-admin';
import * as path from 'path';
import * as fs from 'fs';

// Initialize Firebase Admin (Using placeholder or GOOGLE_APPLICATION_CREDENTIALS)
if (!admin.apps.length) {
  admin.initializeApp();
}

const db = admin.firestore();

async function seedProviders() {
  const dataPath = path.join(__dirname, 'providers.json');
  const rawData = fs.readFileSync(dataPath, 'utf-8');
  const providers = JSON.parse(rawData);

  const batch = db.batch();
  for (const provider of providers) {
    const docRef = db.collection('providers').doc(provider.provider_id);
    const { _latitude, _longitude } = provider.location.geopoint;
    
    // Convert plain object to Firebase GeoPoint
    provider.location.geopoint = new admin.firestore.GeoPoint(_latitude, _longitude);
    
    batch.set(docRef, provider);
  }

  await batch.commit();
  console.log(`Successfully seeded ${providers.length} providers.`);
}

seedProviders().catch(console.error);
