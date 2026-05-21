import rateLimit from 'express-rate-limit';
import { failure } from '../utils/response';

export const agentLimiter = rateLimit({
  windowMs: 60 * 60 * 1000, // 1 hour
  max: 30, // Limit each IP to 30 requests per windowMs
  handler: (req, res) => {
    res.status(429).json(failure('Too many requests to agent pipeline, please try again later.'));
  },
});

export const generalLimiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100, // Limit each IP to 100 requests per windowMs
  handler: (req, res) => {
    res.status(429).json(failure('Too many requests, please try again later.'));
  },
});
