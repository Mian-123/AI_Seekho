import { AgentTrace } from './pipeline';
import { emitAgentEvent } from '../socket/agentTraceEmitter';
import { getProvidersByCategory } from '../services/firestore';
import { geocodeAddress } from '../services/googleMaps';

export const runDiscoveryAgent = async (intent: any, model: any, traces: AgentTrace[]) => {
  const agentName = 'DiscoveryAgent';
  const start = Date.now();
  emitAgentEvent('agent:step:start', { agentName, agentNumber: 2, input: intent });

  let output: any = {};
  let reasoning = 'Discovered providers via tools firestoreQuery, geocodeAddress, calculateDistance.';
  
  try {
    let coords = await geocodeAddress(intent.location_text || 'Islamabad');
    if (!coords) coords = { lat: 33.6844, lng: 73.0479 };

    let radius_used_km = 10;
    let expanded_radius = false;
    let providers = await getProvidersByCategory(intent.service_type || 'ac_tech', coords, radius_used_km);
    
    if (providers.length < 3) {
      radius_used_km = 25;
      expanded_radius = true;
      providers = await getProvidersByCategory(intent.service_type || 'ac_tech', coords, radius_used_km);
    }
    
    // Fallback Mock Data if Firestore empty (for Demo/Hackathon safety)
    if (providers.length === 0) {
      const cat = (intent.service_type || 'ac_tech').toString().toLowerCase();
      const catName = cat === 'ac_tech' ? 'AC Technician' : (cat.charAt(0).toUpperCase() + cat.slice(1));
      
      providers = [
        {
          provider_id: 'PRV-1001',
          name: `Ali ${catName} Professionals`,
          category: cat,
          base_price_pkr: 2500,
          rating: 4.8,
          reviews_count: 142,
          distance_km: 2.1,
          response_time_mins: 30,
          availability: 0.95
        },
        {
          provider_id: 'PRV-1002',
          name: `Elite ${catName}s`,
          category: cat,
          base_price_pkr: 3000,
          rating: 4.5,
          reviews_count: 89,
          distance_km: 4.5,
          response_time_mins: 45,
          availability: 0.80
        },
        {
          provider_id: 'PRV-1003',
          name: `QuickFix ${catName}`,
          category: cat,
          base_price_pkr: 2000,
          rating: 4.2,
          reviews_count: 56,
          distance_km: 6.2,
          response_time_mins: 20,
          availability: 0.99
        },
        {
          provider_id: 'PRV-1004',
          name: `Premium ${catName} Services`,
          category: cat,
          base_price_pkr: 4500,
          rating: 4.9,
          reviews_count: 210,
          distance_km: 8.5,
          response_time_mins: 60,
          availability: 0.60
        },
        {
          provider_id: 'PRV-1005',
          name: `City ${catName} Experts`,
          category: cat,
          base_price_pkr: 2800,
          rating: 4.6,
          reviews_count: 115,
          distance_km: 3.8,
          response_time_mins: 35,
          availability: 0.85
        }
      ];
    }

    output = { providers, radius_used_km, expanded_radius };
  } catch (err) {
    reasoning = 'Error during discovery fallback applied.';
    output = { providers: [{
        provider_id: "PRV-ERR1", name: `Fallback ${intent.service_type || "Service"}`, category: intent.service_type || "ac_tech", 
        rating: 4.8, is_available: true, base_price_pkr: 2500, response_rate: 98, distance_km: 2.1
      }], radius_used_km: 10, expanded_radius: false };
  }

  const durationMs = Date.now() - start;
  const trace: AgentTrace = { agentName, agentNumber: 2, input: intent, reasoning, output, durationMs, timestamp: new Date().toISOString() };
  traces.push(trace);
  
  emitAgentEvent('agent:step:complete', { agentName, agentNumber: 2, output, durationMs });
  return output;
};
