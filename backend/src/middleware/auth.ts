import { Request, Response, NextFunction } from 'express';
import { auth } from '../config/firebase';
import { failure } from '../utils/response';
import { logger } from '../utils/logger';

declare global {
  namespace Express {
    interface Request {
      user?: any;
    }
  }
}

export const verifyFirebaseToken = async (req: Request, res: Response, next: NextFunction) => {
  const authHeader = req.headers.authorization;
  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    res.status(401).json(failure('Unauthorized: No token provided'));
    return;
  }

  const token = authHeader.split('Bearer ')[1];
  try {
    const decodedToken = await auth.verifyIdToken(token);
    req.user = decodedToken;
    next();
  } catch (error) {
    logger.error('Error verifying Firebase token', { error });
    res.status(401).json(failure('Unauthorized: Invalid token'));
  }
};
