import { Router } from 'express';
import { auth, db } from '../config/firebase';
import jwt from 'jsonwebtoken';
import { success, failure } from '../utils/response';
import { verifyFirebaseToken } from '../middleware/auth';

const router = Router();

router.post('/register', async (req, res) => {
  try {
    const { email, password, name, phone } = req.body;
    if (!email || !password || password.length < 8) {
      return res.status(400).json(failure('Invalid email or password must be >= 8 chars'));
    }
    const userRecord = await auth.createUser({ email, password, displayName: name });
    const userDoc = {
      uid: userRecord.uid,
      email,
      name,
      phone,
      created_at: new Date().toISOString()
    };
    await db.collection('users').doc(userRecord.uid).set(userDoc);
    const token = jwt.sign({ uid: userRecord.uid }, process.env.JWT_SECRET || 'secret', { expiresIn: '7d' });
    res.json(success({ token, user: userDoc }));
  } catch (err: any) {
    res.status(400).json(failure(err.message));
  }
});

router.post('/login', verifyFirebaseToken, async (req, res) => {
  try {
    const user = req.user; // from verifyFirebaseToken
    await db.collection('users').doc(user.uid).set({
      last_active: new Date().toISOString()
    }, { merge: true });
    const token = jwt.sign({ uid: user.uid }, process.env.JWT_SECRET || 'secret', { expiresIn: '7d' });
    res.json(success({ token }));
  } catch (err: any) {
    res.status(400).json(failure(err.message));
  }
});

router.get('/me', verifyFirebaseToken, async (req, res) => {
  try {
    const doc = await db.collection('users').doc(req.user.uid).get();
    res.json(success(doc.data()));
  } catch (err: any) {
    res.status(500).json(failure(err.message));
  }
});

export default router;
