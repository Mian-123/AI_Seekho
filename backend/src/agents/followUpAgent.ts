import { AgentTrace } from './pipeline';
import { emitAgentEvent } from '../socket/agentTraceEmitter';
import { sendNotification } from '../services/fcm';

export const runFollowUpAgent = async (booking: any, model: any, traces: AgentTrace[]) => {
  const agentName = 'FollowUpAgent';
  const start = Date.now();
  emitAgentEvent('agent:step:start', { agentName, agentNumber: 5, input: booking });

  const reasoning = 'Simulating 5 lifecycle events for hackathon showcase via Hackathon Mode. All node-cron triggers bypassed to fire immediately.';
  const output: any = { notifications: [], cron_jobs_registered: 0 };

  const events = [
    { event: 'Booking confirmed notification', delayMs: 100 },
    { event: 'Pre-appointment reminder', delayMs: 200 },
    { event: 'Provider en route', delayMs: 300 },
    { event: 'Service completion check', delayMs: 400 },
    { event: 'Rating request', delayMs: 500 }
  ];

  for (const e of events) {
    output.notifications.push({
      event: e.event,
      scheduled_time: new Date(Date.now() + e.delayMs).toISOString(),
      fired: true,
      message: `Simulated: ${e.event} for ${booking.booking_id}`
    });
    try {
      await sendNotification(booking.user_id || 'demo-user', 'Follow Up', e.event, { booking_id: booking.booking_id });
    } catch (err) {}
  }

  const durationMs = Date.now() - start;
  const trace: AgentTrace = { agentName, agentNumber: 5, input: booking, reasoning, output, durationMs, timestamp: new Date().toISOString() };
  traces.push(trace);
  
  emitAgentEvent('agent:step:complete', { agentName, agentNumber: 5, output, durationMs });
  return output;
};
