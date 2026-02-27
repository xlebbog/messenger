import { Router } from "express";
import jwt from "jsonwebtoken";
import { pool } from "../../shared/db";
import { broadcastNewMessage } from "../../ws/ws-server";

export const chatsRouter = Router();

function getUserId(req: any): string | null {
  const auth = req.headers.authorization || "";
  const token = auth.startsWith("Bearer ") ? auth.slice(7) : null;
  if (!token) return null;
  try {
    const decoded = jwt.verify(token, process.env.JWT_SECRET || "dev-secret") as any;
    return decoded.sub as string;
  } catch {
    return null;
  }
}

chatsRouter.get("/", async (req, res) => {
  const userId = getUserId(req);
  if (!userId) return res.status(401).json({ error: "unauthorized" });

  const result = await pool.query(
    `
    SELECT c.id,
           c.is_direct,
           c.created_at,
           (SELECT m.content
              FROM messages m
             WHERE m.chat_id = c.id
             ORDER BY m.created_at DESC
             LIMIT 1) as last_message
      FROM chats c
      JOIN chat_participants cp ON cp.chat_id = c.id
     WHERE cp.user_id = $1
     ORDER BY c.created_at DESC
  `,
    [userId]
  );
  res.json(result.rows);
});

chatsRouter.get("/:id/messages", async (req, res) => {
  const userId = getUserId(req);
  if (!userId) return res.status(401).json({ error: "unauthorized" });
  const chatId = req.params.id;

  const result = await pool.query(
    `
    SELECT id, chat_id, sender_id, type, content, created_at, status
      FROM messages
     WHERE chat_id = $1
     ORDER BY created_at ASC
  `,
    [chatId]
  );
  res.json(result.rows);
});

chatsRouter.post("/:id/messages", async (req, res) => {
  const userId = getUserId(req);
  if (!userId) return res.status(401).json({ error: "unauthorized" });
  const chatId = req.params.id;
  const { type = "text", content } = req.body || {};
  if (!content) return res.status(400).json({ error: "content required" });

  const result = await pool.query(
    `
    INSERT INTO messages (chat_id, sender_id, type, content)
    VALUES ($1, $2, $3, $4)
    RETURNING id, chat_id, sender_id, type, content, created_at, status
  `,
    [chatId, userId, type, content]
  );
  const message = result.rows[0];

  broadcastNewMessage(message);

  res.status(201).json(message);
});

