import { Router } from "express";
import fs from "fs";
import path from "path";
import { randomUUID } from "crypto";

export const mediaRouter = Router();

const uploadsDir = path.join(process.cwd(), "uploads");

if (!fs.existsSync(uploadsDir)) {
  fs.mkdirSync(uploadsDir, { recursive: true });
}

mediaRouter.post("/upload", (req, res) => {
  const chunks: Buffer[] = [];
  req.on("data", (chunk) => {
    chunks.push(chunk as Buffer);
  });
  req.on("end", () => {
    const buffer = Buffer.concat(chunks);
    const id = randomUUID();
    const filePath = path.join(uploadsDir, id);
    fs.writeFileSync(filePath, buffer);
    res.status(201).json({ id });
  });
});

mediaRouter.get("/:id", (req, res) => {
  const filePath = path.join(uploadsDir, req.params.id);
  if (!fs.existsSync(filePath)) {
    return res.status(404).end();
  }
  res.sendFile(filePath);
});

