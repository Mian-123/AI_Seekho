import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import { generalLimiter } from './middleware/rateLimiter';
import { errorHandler } from './middleware/errorHandler';

import authRoutes from './routes/auth';
import providerRoutes from './routes/providers';
import agentRoutes from './routes/agent';
import bookingRoutes from './routes/bookings';
import healthRoutes from './routes/health';
import mapsRoutes from './routes/maps';

const app = express();

app.use(helmet());
app.use(cors({
  origin: ['http://localhost:3001', 'http://127.0.0.1:3001', 'http://localhost:5173'],
  methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization'],
  credentials: false,
}));
app.use(express.json());

// Routes
app.use('/api/v1/health', healthRoutes);
app.use('/api/v1/auth', generalLimiter, authRoutes);
app.use('/api/v1/providers', generalLimiter, providerRoutes);
app.use('/api/v1/agent', agentRoutes);
app.use('/api/v1/bookings', generalLimiter, bookingRoutes);
app.use('/api/v1/maps', generalLimiter, mapsRoutes);

// Error handling
app.use(errorHandler);

export default app;
