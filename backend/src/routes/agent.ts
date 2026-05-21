import { Router } from 'express';
import { verifyFirebaseToken } from '../middleware/auth';
import { agentLimiter } from '../middleware/rateLimiter';
import { success, failure } from '../utils/response';
import { db } from '../config/firebase';
import { runPipeline } from '../agents/pipeline';

const router = Router();

router.post('/process', agentLimiter, async (req, res) => {
  try {
    const { user_input, user_location } = req.body;
    let userId = 'demo-user';
    if ((req as any).user) userId = (req as any).user.uid;
    
    const result = await runPipeline(user_input, user_location, userId);
    res.json(success(result));
  } catch (err: any) {
    res.status(500).json(failure(err.message));
  }
});

router.get('/trace/:traceId', async (req, res) => {
  try {
    const doc = await db.collection('agent_traces').doc(req.params.traceId).get();
    if (!doc.exists) return res.status(404).json(failure('Trace not found'));
    res.json(success(doc.data()));
  } catch (err: any) {
    res.status(500).json(failure(err.message));
  }
});

export default router;
