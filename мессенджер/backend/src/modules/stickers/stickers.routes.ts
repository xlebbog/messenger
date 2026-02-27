import { Router } from "express";
import { pool } from "../../shared/db";

export const stickersRouter = Router();

stickersRouter.get("/packs", async (_req, res) => {
  const result = await pool.query(`SELECT id, title FROM sticker_packs`);
  res.json(result.rows);
});

stickersRouter.get("/:packId", async (req, res) => {
  const packId = req.params.packId;
  const result = await pool.query(
    `SELECT id, pack_id, emoji, media_id FROM stickers WHERE pack_id = $1`,
    [packId]
  );
  res.json(result.rows);
});

