import { GoogleGenerativeAI } from '@google/generative-ai';
import { runIntentAgent } from './intentAgent';
import { runDiscoveryAgent } from './discoveryAgent';
import { runRankingAgent } from './rankingAgent';
import { runBookingAgent } from './bookingAgent';
import { runFollowUpAgent } from './followUpAgent';
import { saveAgentTrace } from '../services/firestore';
import { emitAgentEvent } from '../socket/agentTraceEmitter';
import dotenv from 'dotenv';
dotenv.config();

const ai = new GoogleGenerativeAI(process.env.GOOGLE_AI_API_KEY || 'mock-key');
const model = ai.getGenerativeModel({ model: 'gemini-2.0-flash' });

export interface AgentTrace {
  agentName: string;
  agentNumber: number;
  input: any;
  reasoning: string;
  output: any;
  durationMs: number;
  timestamp: string;
}

export const runPipeline = async (userInput: string, userLocation: any, userId: string = 'demo-user') => {
  const traceId = 'TRC-' + Date.now();
  const traces: AgentTrace[] = [];
  const startPipelineTime = Date.now();

  emitAgentEvent('agent:pipeline:start', { traceId, userInput, timestamp: new Date().toISOString() });

  try {
    // Agent 1: Intent
    const intentResult = await runIntentAgent(userInput, userLocation, model, traces);
    if (intentResult.clarification_needed) {
      return { status: 'CLARIFICATION_NEEDED', message: intentResult.clarification_question, traces };
    }

    // Agent 2: Discovery
    const discoveryResult = await runDiscoveryAgent(intentResult, model, traces);
    if (!discoveryResult.providers || discoveryResult.providers.length === 0) {
      return { status: 'NO_PROVIDERS_FOUND', traces };
    }

    // Agent 3: Ranking
    const rankingResult = await runRankingAgent(discoveryResult, model, traces);

    // Agent 4: Booking
    const topProvider = rankingResult.recommended;
    const bookingResult = await runBookingAgent(intentResult, topProvider, userId, model, traces);

    // Agent 5: Follow-Up
    const followUpResult = await runFollowUpAgent(bookingResult, model, traces);

    const totalDurationMs = Date.now() - startPipelineTime;
    const fullTrace = { traceId, traces, totalDurationMs, bookingId: bookingResult.booking_id };
    await saveAgentTrace(fullTrace);

    // Emit full data so Flutter socket listeners can parse without HTTP fallback
    emitAgentEvent('agent:pipeline:complete', {
      bookingId: bookingResult.booking_id,
      totalDurationMs,
      booking: bookingResult,
      providers: discoveryResult.providers || [],
      traces
    });

    return { status: 'SUCCESS', result: { intent: intentResult, discovery: discoveryResult, ranking: rankingResult, booking: bookingResult, followUp: followUpResult, providers: discoveryResult.providers || [] }, traces };
  } catch (error: any) {
    emitAgentEvent('agent:error', { agentName: 'Pipeline', error: error.message });
    throw error;
  }
};

export const ToolRegistry = {
  firestoreQuery: async (collection: string, filters: any) => { return []; },
  firestoreWrite: async (collection: string, docId: string, data: any) => { return true; },
  sheetsAppend: async (data: any) => { return true; },
  geocodeAddress: async (addr: string) => { return {lat: 33.6844, lng: 73.0479}; },
  calculateDistance: (lat1: number, lng1: number, lat2: number, lng2: number) => { return 5; },
  translateText: async (text: string) => { return { translated: text, detectedLanguage: 'en'}; },
  sendFCM: async (userId: string, title: string, body: string) => { return true; }
};
