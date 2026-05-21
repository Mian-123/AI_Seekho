import { Request, Response, NextFunction } from 'express';
import { AnyZodObject, ZodError } from 'zod';
import { failure } from '../utils/response';

export const validateBody = (schema: AnyZodObject) => {
  return async (req: Request, res: Response, next: NextFunction) => {
    try {
      await schema.parseAsync(req.body);
      next();
    } catch (error) {
      if (error instanceof ZodError) {
        res.status(400).json(failure('Validation failed: ' + error.errors.map(e => e.message).join(', ')));
        return;
      }
      res.status(400).json(failure('Validation failed'));
    }
  };
};
