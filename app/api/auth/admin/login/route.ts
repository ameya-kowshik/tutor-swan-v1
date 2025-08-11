// app/api/auth/admin/login/route.ts
import { NextResponse } from 'next/server';
import { prisma } from '@/lib/prisma';
import { compare } from 'bcryptjs';
import { generateAccessToken, generateRefreshToken } from '@/lib/jwt';
import { adminStatus } from '@prisma/client';
import { createHash } from 'crypto';

export async function POST(req: Request) {
  try {
    const { email, password } = await req.json();

    if (!email || !password) {
      return NextResponse.json({ error: 'Email and password are required.' }, { status: 400 });
    }

    const admin = await prisma.admin.findUnique({ where: { email } });

    if (!admin) {
      return NextResponse.json({ error: 'Admin not found.' }, { status: 404 });
    }

    if (!admin.emailVerified) {
      return NextResponse.json({ error: 'Account not verified.' }, { status: 403 });
    }

    if (admin.status !== adminStatus.ACTIVE) {
      return NextResponse.json(
        { error: 'Account not activated. Complete payment to activate.' },
        { status: 403 }
      );
    }

    const isMatch = await compare(password, admin.password);
    if (!isMatch) {
      return NextResponse.json({ error: 'Invalid password.' }, { status: 401 });
    }

    // Generate tokens
    const { token: accessToken } = generateAccessToken({ sub: admin.id, role: 'admin' });
    const { token: refreshToken, jti } = generateRefreshToken({ sub: admin.id, role: 'admin' });

    // Store hashed refresh token in DB
    const hashedRefresh = createHash('sha256').update(refreshToken).digest('hex');
    await prisma.refreshToken.create({
      data: {
        jti,
        tokenHash: hashedRefresh,
        adminId: admin.id,
        expiresAt: new Date(Date.now() + 30 * 24 * 60 * 60 * 1000), // 30 days
      },
    });

    // Prepare response and set cookies
    const res = NextResponse.json({
      message: 'Login successful',
      admin: {
        id: admin.id,
        name: admin.name,
        email: admin.email,
        instituteId: admin.institute_id,
      },
    });

    res.cookies.set({
      name: 'access_token',
      value: accessToken,
      httpOnly: true,
      secure: process.env.NODE_ENV === 'production',
      sameSite: 'strict',
      path: '/',
      maxAge: 15 * 60, // 15 min
    });

    res.cookies.set({
      name: 'refresh_token',
      value: refreshToken,
      httpOnly: true,
      secure: process.env.NODE_ENV === 'production',
      sameSite: 'strict',
      path: '/',
      maxAge: 30 * 24 * 60 * 60, // 30 days
    });

    return res;
  } catch (err) {
    console.error('[ADMIN_LOGIN_ERROR]', err);
    return NextResponse.json({ error: 'Something went wrong.' }, { status: 500 });
  }
}
