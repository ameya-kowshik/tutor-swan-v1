import type { NextRequest } from 'next/server';
import { prisma } from '@/lib/prisma';
import { createHash } from 'crypto';
import type { JwtPayload } from 'jsonwebtoken';
import type { RefreshPayload } from '@/lib/jwt';
import {
  verifyAccessToken,
  verifyRefreshToken,
  generateAccessToken,
  generateRefreshToken,
} from '@/lib/jwt';

export interface VerifyResult {
  valid: boolean;
  status?: number;
  message?: string;
  user?: JwtPayload;
  newAccessToken?: string;
  newRefreshToken?: string;
}

export async function verifyRequestToken(
  req: NextRequest,
  allowedRoles?: string[]
): Promise<VerifyResult> {
  const accessToken = req.cookies.get('access_token')?.value;
  const refreshToken = req.cookies.get('refresh_token')?.value;

  // 1) Try Access token first
  if (accessToken) {
    try {
      const decoded = verifyAccessToken<JwtPayload>(accessToken);
      if (allowedRoles && decoded.role && !allowedRoles.includes(decoded.role)) {
        return { valid: false, status: 403, message: 'Access denied' };
      }
      return { valid: true, user: decoded };
    } catch (err: any) {
      // If it's not expired, treat as invalid
      if (err.name !== 'TokenExpiredError') {
        return { valid: false, status: 401, message: 'Invalid access token' };
      }
      // else: expired — fallthrough to refresh attempt
    }
  }

  // 2) Access missing or expired -> try refresh token again 
  if (!refreshToken) {
    return { valid: false, status: 401, message: 'No token provided' };
  }

  try {
    const payload = verifyRefreshToken<RefreshPayload>(refreshToken);
    const rtJti = payload.jti;
    if (!rtJti) return { valid: false, status: 401, message: 'Invalid refresh token (no jti)' };


    // Find stored refresh token by jti
    const existing = await prisma.refreshToken.findUnique({ where: { jti: rtJti } });
    const hashedIncoming = createHash('sha256').update(refreshToken).digest('hex');

    if (!existing) return { valid: false, status: 401, message: 'Refresh token not found' };
    if (existing.revoked) return { valid: false, status: 401, message: 'Refresh token revoked' };
    if (existing.expiresAt.getTime() <= Date.now()) {
      return { valid: false, status: 401, message: 'Refresh token expired' };
    }
    if (existing.tokenHash !== hashedIncoming) {
      return { valid: false, status: 401, message: 'Refresh token mismatch' };
    }

    // All good -> rotate refresh token and issue new access token
    const { token: newAccessToken } = generateAccessToken({ sub: payload.sub, role: payload.role });
    const { token: newRefreshToken, jti: newRtJti } = generateRefreshToken({ sub: payload.sub, role: payload.role });
    const newHash = createHash('sha256').update(newRefreshToken).digest('hex');
    const expiresAt = new Date(Date.now() + 30 * 24 * 60 * 60 * 1000); // match your REFRESH_EXP (adjust if needed)

    // create DB transaction: revoke old, store new
    const createData: any = {
      jti: newRtJti,
      tokenHash: newHash,
      expiresAt,
      revoked: false,
    };
    // attach correct FK depending on role
    if (payload.role === 'admin') createData.adminId = payload.sub;
    else if (payload.role === 'teacher') createData.teacherId = payload.sub;
    else if (payload.role === 'student') createData.studentId = payload.sub;

    await prisma.$transaction([
      prisma.refreshToken.update({
        where: { jti: rtJti },
        data: { revoked: true, replacedBy: newRtJti },
      }),
      prisma.refreshToken.create({ data: createData }),
    ]);

    // verify new access token for role check
    const decodedNew = verifyAccessToken<JwtPayload>(newAccessToken);
    if (allowedRoles && decodedNew.role && !allowedRoles.includes(decodedNew.role)) {
      return { valid: false, status: 403, message: 'Access denied (role)' };
    }

    return {
      valid: true,
      user: decodedNew,
      newAccessToken,
      newRefreshToken,
    };
  } catch (err: any) {
    // any verification errors -> unauthorized
    return { valid: false, status: 401, message: 'Invalid or expired refresh token' };
  }
}
