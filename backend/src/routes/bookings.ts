import { Router } from 'express';
import { verifyFirebaseToken } from '../middleware/auth';
import { getUserBookings, getBookingById, updateBookingStatus } from '../services/firestore';
import { success, failure } from '../utils/response';

const router = Router();

router.get('/', verifyFirebaseToken, async (req, res) => {
  try {
    const bookings = await getUserBookings(req.user.uid);
    res.json(success(bookings));
  } catch (err: any) {
    res.status(500).json(failure(err.message));
  }
});

router.get('/:id', verifyFirebaseToken, async (req, res) => {
  try {
    const booking = await getBookingById(req.params.id as string);
    if (!booking) return res.status(404).json(failure('Not found'));
    res.json(success(booking));
  } catch (err: any) {
    res.status(500).json(failure(err.message));
  }
});

router.patch('/:id/status', verifyFirebaseToken, async (req, res) => {
  try {
    const { status } = req.body;
    await updateBookingStatus(req.params.id as string, status);
    res.json(success({ status }));
  } catch (err: any) {
    res.status(500).json(failure(err.message));
  }
});

export default router;
