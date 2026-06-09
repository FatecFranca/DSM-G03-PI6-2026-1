import type { Response, NextFunction } from "express";
import jwt from "jsonwebtoken";

import type { JwtPayload } from "jsonwebtoken";

import type { AuthRequest } from "./auth.types";

export function authMiddleware(req: AuthRequest, res: Response, next: NextFunction) {
  const authHeader = req.headers.authorization;
  if (!authHeader || !authHeader.startsWith("Bearer ")) {
    return res.status(401).json({ message: "Missing or invalid authorization header" });
  }

  const token = authHeader.substring("Bearer ".length);
  const secret = process.env.JWT_SECRET;

  if (!secret) {
    return res.status(500).json({ message: "JWT_SECRET is not configured" });
  }

  try {
    const decoded = jwt.verify(token, secret);
    if (typeof decoded === "string" || decoded === null || typeof decoded !== "object") {
      return res.status(401).json({ message: "Invalid token" });
    }

    const payload = decoded as JwtPayload & { email?: string };
    const sub = typeof payload.sub === "string" ? payload.sub : undefined;
    const email = typeof payload.email === "string" ? payload.email : undefined;

    if (!sub || !email) {
      return res.status(401).json({ message: "Invalid token" });
    }

    req.user = { sub, email };
    return next();
  } catch {
    return res.status(401).json({ message: "Invalid token" });
  }
}

