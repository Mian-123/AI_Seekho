import { Server, Socket } from 'socket.io';
import { Server as HttpServer } from 'http';

let io: Server;

export const initSocket = (server: HttpServer) => {
  io = new Server(server, {
    cors: {
      origin: '*',
      methods: ['GET', 'POST']
    }
  });

  const agentNamespace = io.of('/agent-trace');
  
  agentNamespace.on('connection', (socket: Socket) => {
    console.log('Client connected to agent trace:', socket.id);
    socket.on('disconnect', () => console.log('Client disconnected:', socket.id));
  });
};

export const emitAgentEvent = (event: string, data: any) => {
  if (io) {
    io.of('/agent-trace').emit(event, data);
  }
};
