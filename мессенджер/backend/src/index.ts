import "reflect-metadata";
import express from "express";
import cors from "cors";
import http from "http";
import { WebSocketServer } from "ws";
import { json } from "express";
import { authRouter } from "./modules/auth/auth.routes";
import { chatsRouter } from "./modules/chats/chats.routes";
import { mediaRouter } from "./modules/media/media.routes";
import { stickersRouter } from "./modules/stickers/stickers.routes";
import { initWebSocketServer } from "./ws/ws-server";
import { initDb } from "./shared/db";

const PORT = process.env.PORT || 4000;

async function bootstrap() {
  await initDb();

  const app = express();
  app.use(cors());
  app.use(json());

  app.use("/auth", authRouter);
  app.use("/chats", chatsRouter);
  app.use("/media", mediaRouter);
  app.use("/stickers", stickersRouter);

  const server = http.createServer(app);

  const wss = new WebSocketServer({ server, path: "/ws" });
  initWebSocketServer(wss);

  server.listen(PORT, () => {
    console.log(`Messenger backend listening on http://localhost:${PORT}`);
  });
}

bootstrap().catch((err) => {
  console.error("Failed to start server", err);
  process.exit(1);
});

