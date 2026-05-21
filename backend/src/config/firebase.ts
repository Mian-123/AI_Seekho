import * as admin from 'firebase-admin';
import dotenv from 'dotenv';
dotenv.config();

let initialized = false;

// Initialize Firebase Admin SDK safely
try {
  if (!admin.apps.length && process.env.FIREBASE_PROJECT_ID) {
    admin.initializeApp({
      credential: admin.credential.cert({
        projectId: process.env.FIREBASE_PROJECT_ID,
        clientEmail: process.env.FIREBASE_CLIENT_EMAIL,
        privateKey: process.env.FIREBASE_PRIVATE_KEY?.replace(/\\n/g, '\n'),
      }),
    });
    initialized = true;
  } else if (!admin.apps.length) {
    console.warn('Firebase config missing. Running in MOCK mode.');
  }
} catch (error) {
  console.error('Firebase admin initialization error', error);
}

import * as fs from 'fs';
import * as path from 'path';

let mockProviders: any[] = [];
try {
  const dataPath = path.resolve(__dirname, '../../../mock-data/providers.json');
  mockProviders = JSON.parse(fs.readFileSync(dataPath, 'utf8'));
} catch (e) {
  console.log('Could not load providers.json for mock db', e);
}

const createMockCollection = (name: string, filters: any[] = []) => {
  return {
    doc: (id?: string) => ({
      set: async (data: any) => console.log(`Mock set in ${name}:`, data),
      get: async () => ({ exists: true, data: () => ({ mock: true }) }),
      update: async (data: any) => console.log(`Mock update in ${name}:`, data),
      id: id || 'mock-id'
    }),
    add: async (data: any) => console.log(`Mock add in ${name}:`, data),
    where: (field: string, op: string, val: any) => {
      return createMockCollection(name, [...filters, { field, op, val }]);
    },
    orderBy: () => createMockCollection(name, filters),
    get: async () => {
      let results = name === 'providers' ? mockProviders : [];
      
      for (const filter of filters) {
        results = results.filter(item => {
          if (filter.op === '==') return item[filter.field] === filter.val;
          return true;
        });
      }

      const mockSnapshot = results.map(item => ({
        data: () => item
      }));
      (mockSnapshot as any).forEach = (cb: any) => mockSnapshot.map(cb);
      return mockSnapshot;
    }
  };
};

const mockDb: any = {
  collection: (name: string) => createMockCollection(name),
  batch: () => ({
    set: () => {},
    commit: async () => {}
  })
};

const mockAuth: any = {
  createUser: async () => ({ uid: 'mock-uid' }),
  verifyIdToken: async () => ({ uid: 'mock-uid', email: 'test@test.com' })
};

const mockMessaging: any = {
  send: async (payload: any) => console.log('Mock FCM sent:', payload)
};

export const db = initialized ? admin.firestore() : mockDb;
export const auth = initialized ? admin.auth() : mockAuth;
export const messaging = initialized ? admin.messaging() : mockMessaging;
