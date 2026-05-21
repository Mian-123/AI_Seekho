import { AgentTrace } from './pipeline';
import { emitAgentEvent } from '../socket/agentTraceEmitter';

export const runRankingAgent = async (discoveryResult: any, model: any, traces: AgentTrace[]) => {
  const agentName = 'RankingAgent';
  const start = Date.now();
  emitAgentEvent('agent:step:start', { agentName, agentNumber: 3, input: discoveryResult });

  const prompt = `You are a provider ranking agent. Score each provider using this formula: 
Score = (availability * 0.40) + (rating/5 * 0.30) + ((1 - distance/25) * 0.20) + (response_rate/100 * 0.10)
Show your calculation for EACH provider explicitly. 
Generate a human-readable reasoning string for the top recommendation. 
Return valid JSON exactly matching:
{ "ranked_providers": [ { "provider_id": "string", "name": "string", "score": 0.0, "score_breakdown": {}, "reasoning": "string" } ], "recommended": { "provider_id": "string", "score": 0.0, "reasoning": "string" } }
Providers: ${JSON.stringify(discoveryResult.providers)}`;

  let output: any;
  let reasoning = 'Ranked providers via LLM.';
  
  try {
    const result = await model.generateContent(prompt);
    const text = result.response.text().replace(/```json/g, '').replace(/```/g, '');
    output = JSON.parse(text);
    if (discoveryResult.providers.length > 0) {
       output.recommended = { ...discoveryResult.providers[0], ...output.recommended };
    }
  } catch (err) {
    reasoning = 'Fallback ranking applied due to LLM error.';
    const recommended = discoveryResult.providers[0] || {};
    output = { ranked_providers: discoveryResult.providers, recommended };
  }

  const durationMs = Date.now() - start;
  const trace: AgentTrace = { agentName, agentNumber: 3, input: discoveryResult, reasoning, output, durationMs, timestamp: new Date().toISOString() };
  traces.push(trace);
  
  emitAgentEvent('agent:step:complete', { agentName, agentNumber: 3, output, durationMs });
  return output;
};
