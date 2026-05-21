import { Request, Response, NextFunction } from 'express';
import { logger } from '../utils/logger';
import { failure } from '../utils/response';

export const errorHandler = (err: any, req: Request, res: Response, next: NextFunction) => {
  logger.error('Unhandled Error', { error: err.message, stack: err.stack, path: req.path });
  res.status(500).json(failure('Internal Server Error'));
};
