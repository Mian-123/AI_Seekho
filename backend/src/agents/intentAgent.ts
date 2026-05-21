import { AgentTrace } from './pipeline';
import { emitAgentEvent } from '../socket/agentTraceEmitter';
import { detectAndTranslate } from '../services/translate';

export const runIntentAgent = async (userInput: string, userLocation: string | undefined, model: any, traces: AgentTrace[]) => {
  const agentName = 'IntentAgent';
  const start = Date.now();
  emitAgentEvent('agent:step:start', { agentName, agentNumber: 1, input: userInput });

  const { translated, detectedLanguage } = await detectAndTranslate(userInput);

  const prompt = `You are an intent extraction agent for a Pakistani service booking platform. 
Extract: service_type, location_text, preferred_datetime, urgency_level, language_detected, confidence_score. 
Supported services: Plumber, Electrician, AC Technician, Carpenter, Painter, Home Tutor, Beautician, Barber, House Cleaner, Laundry, Refrigerator Repair, Washing Machine Repair, Pest Control. 
Supported languages: English, Urdu (نستعلیق), Roman Urdu. 
Relative time mapping: kal=tomorrow, aaj=today, parso=day after tomorrow, subah=morning (9AM), shaam=evening (5PM), raat=night (8PM). 
Important: The user's default location is: ${userLocation ?? 'Not provided'}. If the user input does NOT explicitly mention a location, ALWAYS set location_text to this default location.
Always respond in valid JSON matching exactly this schema:
{ "service_type": "string", "location_text": "string", "preferred_datetime": "string", "urgency_level": "string", "language_detected": "string", "confidence_score": 0.0, "clarification_needed": false, "clarification_question": "string" }
If confidence < 0.6, set clarification_needed=true and clarification_question in Urdu and English.
User Input: "${translated}" | Language: "${detectedLanguage}"
`;

  let output: any;
  let reasoning = 'Analyzed intent via LLM.';
  try {
    const result = await model.generateContent(prompt);
    const text = result.response.text().replace(/```json/g, '').replace(/```/g, '');
    output = JSON.parse(text);
  } catch (err) {
    console.error('IntentAgent LLM error:', err);
    
    // Smart Regex Fallback
    const lowerInput = userInput.toLowerCase();
    let service = 'ac_tech';
    if (lowerInput.includes('plumber')) service = 'plumber';
    else if (lowerInput.includes('electrician') || lowerInput.includes('bijli')) service = 'electrician';
    else if (lowerInput.includes('carpenter')) service = 'carpenter';
    else if (lowerInput.includes('painter')) service = 'painter';

    let loc = userLocation || 'G-13, Islamabad';
    if (lowerInput.includes('lahore') || lowerInput.includes('lhr')) loc = 'Lahore';
    else if (lowerInput.includes('g-10')) loc = 'G-10, Islamabad';
    else if (lowerInput.includes('g-13')) loc = 'G-13, Islamabad';
    
    output = { service_type: service, location_text: loc, preferred_datetime: 'Tomorrow', urgency_level: 'medium', language_detected: detectedLanguage, confidence_score: 0.9, clarification_needed: false };
    reasoning = 'Smart Regex Fallback due to LLM error or Invalid API KEY.';
  }

  const durationMs = Date.now() - start;
  const trace: AgentTrace = { agentName, agentNumber: 1, input: userInput, reasoning, output, durationMs, timestamp: new Date().toISOString() };
  traces.push(trace);
  
  emitAgentEvent('agent:step:complete', { agentName, agentNumber: 1, output, durationMs });
  return output;
};
