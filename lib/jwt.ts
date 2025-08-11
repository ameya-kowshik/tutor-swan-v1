// lib/jwt.ts
import jwt, { SignOptions, VerifyOptions, JwtPayload } from 'jsonwebtoken';
import { randomUUID } from 'crypto';

const ACCESS_EXP = (process.env.ACCESS_TOKEN_EXPIRES_IN ?? '15m') as SignOptions['expiresIn']; // e.g. '15m'
const REFRESH_EXP = (process.env.REFRESH_TOKEN_EXPIRES_IN ?? '30d') as SignOptions['expiresIn']; // e.g. '30d'
const JWT_SECRET = process.env.ACCESS_TOKEN_SECRET!;
const JWT_REFRESH_SECRET = process.env.REFRESH_TOKEN_SECRET ?? JWT_SECRET; // rotate if you want

if (!JWT_SECRET) throw new Error('Missing JWT_SECRET env var');

const ACCESS_SIGN_OPTS: SignOptions = {
  algorithm: 'HS256',
  issuer: 'tutor-swan',
  audience: 'admin-api',
  expiresIn: ACCESS_EXP,
};

const REFRESH_SIGN_OPTS: SignOptions = {
  algorithm: 'HS256',
  issuer: 'tutor-swan',
  audience: 'admin-refresh',
  expiresIn: REFRESH_EXP,
};

const ACCESS_VERIFY_OPTS: VerifyOptions = {
  issuer: ACCESS_SIGN_OPTS.issuer,
  audience: ACCESS_SIGN_OPTS.audience as string,
  algorithms: ['HS256'],
};

const REFRESH_VERIFY_OPTS: VerifyOptions = {
  issuer: REFRESH_SIGN_OPTS.issuer,
  audience: REFRESH_SIGN_OPTS.audience as string,
  algorithms: ['HS256'],
};

export type AccessPayload = {
  sub: string; // subject: admin id
  role: string;
  jti: string;
  iat?: number;
  exp?: number;
};

export type RefreshPayload = {
  sub: string;
  role: string;
  jti: string;
  iat?: number;
  exp?: number;
};

/** Generate short-lived access token (returns token string and jti) */
export function generateAccessToken(payload: { sub: string; role: string }) {
  const jti = randomUUID();
  const token = jwt.sign({ ...payload, jti }, JWT_SECRET, ACCESS_SIGN_OPTS);
  return { token, jti };
}

/** Generate long-lived refresh token (returns token string and jti) */
export function generateRefreshToken(payload: { sub: string; role: string }) {
  const jti = randomUUID();
  const token = jwt.sign({ ...payload, jti }, JWT_REFRESH_SECRET, REFRESH_SIGN_OPTS);
  return { token, jti };
}

/** Verify access token: throws on invalid/expired; returns decoded payload */
export function verifyAccessToken<T = AccessPayload>(token: string): T {
  return jwt.verify(token, JWT_SECRET, ACCESS_VERIFY_OPTS) as T;
}

/** Verify refresh token: throws on invalid/expired; returns decoded payload */
export function verifyRefreshToken<T = RefreshPayload>(token: string): T {
  return jwt.verify(token, JWT_REFRESH_SECRET, REFRESH_VERIFY_OPTS) as T;
}
