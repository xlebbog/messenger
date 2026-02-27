import { WebSocketServer, WebSocket } from "ws";
import jwt from "jsonwebtoken";

interface AuthedSocket extends WebSocket {
  userId?: string;
}

let globalWss: WebSocketServer | null = null;

export function initWebSocketServer(wss: WebSocketServer) {
  globalWss = wss;
  wss.on("connection", (socket: AuthedSocket, req) => {
    const url = new URL(req.url || "", `http://${req.headers.host}`);
    const token = url.searchParams.get("token");

    if (!token) {
      socket.close();
      return;
    }

    try {
      const decoded = jwt.verify(token, process.env.JWT_SECRET || "dev-secret") as any;
      socket.userId = decoded.sub;
    } catch {
      socket.close();
      return;
    }

    socket.on("message", (data) => {
      try {
        const payload = JSON.parse(data.toString());
        if (payload.type === "ping") {
          socket.send(JSON.stringify({ type: "pong" }));
        }
        // Здесь позже будут события message:new, typing и т.п.
      } catch {
        // ignore malformed
      }
    });
  });
}

export function broadcastNewMessage(message: any) {
  if (!globalWss) return;
  const payload = JSON.stringify({ type: "message:new", message });
  for (const client of globalWss.clients) {
    if (client.readyState === WebSocket.OPEN) {
      client.send(payload);
    }
  }
}


