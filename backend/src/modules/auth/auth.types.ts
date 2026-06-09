import type { Request } from "express";

export interface AuthPayload {
  sub: string;
  email: string;
}

export interface AuthRequest extends Request {
  user?: AuthPayload;
}

