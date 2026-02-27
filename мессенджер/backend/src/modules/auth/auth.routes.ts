import { Router } from "express";
import bcrypt from "bcrypt";
import jwt from "jsonwebtoken";
import { pool } from "../../shared/db";

export const authRouter = Router();

const ACCESS_TOKEN_TTL = "15m";
const REFRESH_TOKEN_TTL = "7d";

function signTokens(payload: Record<string, unknown>) {
  const accessToken = jwt.sign(payload, process.env.JWT_SECRET || "dev-secret", {
    expiresIn: ACCESS_TOKEN_TTL,
  });
  const refreshToken = jwt.sign(
    { ...payload, type: "refresh" },
    process.env.JWT_REFRESH_SECRET || process.env.JWT_SECRET || "dev-refresh",
    { expiresIn: REFRESH_TOKEN_TTL }
  );
  return { accessToken, refreshToken };
}

authRouter.post("/register", async (req, res) => {
  const { phone, username, password, displayName } = req.body || {};
  if (!username || !password) {
    return res.status(400).json({ error: "username and password are required" });
  }

  try {
    const passwordHash = await bcrypt.hash(password, 10);
    const result = await pool.query(
      `
      INSERT INTO users (phone, username, password_hash, display_name)
      VALUES ($1, $2, $3, $4)
      RETURNING id, username, display_name, avatar_url
    `,
      [phone || null, username, passwordHash, displayName || username]
    );

    const user = result.rows[0];
    const tokens = signTokens({ sub: user.id, username: user.username });

    res.status(201).json({ user, ...tokens });
  } catch (err: any) {
    if (err.code === "23505") {
      return res.status(409).json({ error: "username already exists" });
    }
    console.error(err);
    res.status(500).json({ error: "internal_error" });
  }
});

authRouter.post("/login", async (req, res) => {
  const { username, password } = req.body || {};
  if (!username || !password) {
    return res.status(400).json({ error: "username and password are required" });
  }

  try {
    const result = await pool.query(
      `SELECT id, username, password_hash, display_name, avatar_url FROM users WHERE username = $1`,
      [username]
    );
    const user = result.rows[0];
    if (!user) {
      return res.status(401).json({ error: "invalid_credentials" });
    }

    const passwordOk = await bcrypt.compare(password, user.password_hash);
    if (!passwordOk) {
      return res.status(401).json({ error: "invalid_credentials" });
    }

    const tokens = signTokens({ sub: user.id, username: user.username });
    delete user.password_hash;

    res.json({ user, ...tokens });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: "internal_error" });
  }
});

authRouter.post("/refresh", (req, res) => {
  const { refreshToken } = req.body || {};
  if (!refreshToken) {
    return res.status(400).json({ error: "refreshToken required" });
  }

  try {
    const decoded = jwt.verify(
      refreshToken,
      process.env.JWT_REFRESH_SECRET || process.env.JWT_SECRET || "dev-refresh"
    ) as any;
    if (decoded.type !== "refresh") {
      return res.status(400).json({ error: "invalid_token_type" });
    }
    const tokens = signTokens({ sub: decoded.sub, username: decoded.username });
    res.json(tokens);
  } catch {
    return res.status(401).json({ error: "invalid_token" });
  }
});

authRouter.get("/me", async (req, res) => {
  const auth = req.headers.authorization || "";
  const token = auth.startsWith("Bearer ") ? auth.slice(7) : null;
  if (!token) {
    return res.status(401).json({ error: "missing_token" });
  }
  try {
    const decoded = jwt.verify(token, process.env.JWT_SECRET || "dev-secret") as any;
    const result = await pool.query(
      `SELECT id, username, display_name, avatar_url FROM users WHERE id = $1`,
      [decoded.sub]
    );
    const user = result.rows[0];
    if (!user) {
      return res.status(404).json({ error: "user_not_found" });
    }
    res.json(user);
  } catch {
    return res.status(401).json({ error: "invalid_token" });
  }
});

