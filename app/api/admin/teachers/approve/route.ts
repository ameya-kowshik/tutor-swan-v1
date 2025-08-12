import { NextRequest, NextResponse } from "next/server";
import { prisma } from "@/lib/prisma";
import { z } from "zod";
import { UserStatus } from "@prisma/client";
import { verifyRequestToken } from "@/lib/middleware/auth";

const approveTeacherSchema = z.object({
  teacherId: z.string().uuid(),
});

export async function POST(req: NextRequest) {
  try {
    // 1) Authenticate admin via cookies
    const auth = await verifyRequestToken(req, ["admin"]);
    if (!auth.valid) {
      return NextResponse.json({ error: auth.message ?? "Unauthorized" }, { status: auth.status ?? 401 });
    }

    const adminId = String(auth.user?.sub);

    // 2) Validate request body
    const body = await req.json();
    const parsed = approveTeacherSchema.safeParse(body);
    if (!parsed.success) {
      return NextResponse.json({ error: "Validation failed", details: parsed.error.flatten().fieldErrors }, { status: 400 });
    }

    const { teacherId } = parsed.data;

    // 3) Fetch admin to get institute
    const admin = await prisma.admin.findUnique({ where: { id: adminId } });
    if (!admin || !admin.institute_id) {
      return NextResponse.json({ error: "Admin or institute not found" }, { status: 404 });
    }

    // 4) Ensure teacher exists and belongs to the same institute
    const teacher = await prisma.teacher.findUnique({ where: { id: teacherId } });
    if (!teacher) {
      return NextResponse.json({ error: "Teacher not found" }, { status: 404 });
    }
    if (teacher.institute_id !== admin.institute_id) {
      return NextResponse.json({ error: "Teacher does not belong to your institute" }, { status: 403 });
    }

    // 5) Approve teacher (set status to ACTIVE)
    const updated = await prisma.teacher.update({
      where: { id: teacherId },
      data: { status: UserStatus.ACTIVE },
      select: { id: true, name: true, email: true, status: true },
    });

    // 6) Prepare response and set rotated cookies if present
    const res = NextResponse.json({ success: true, teacher: updated }, { status: 200 });
    if (auth.newAccessToken) {
      res.cookies.set({
        name: "access_token",
        value: auth.newAccessToken,
        httpOnly: true,
        secure: process.env.NODE_ENV === "production",
        sameSite: "strict",
        path: "/",
        maxAge: 60 * 15, // 15 minutes
      });
    }
    if (auth.newRefreshToken) {
      res.cookies.set({
        name: "refresh_token",
        value: auth.newRefreshToken,
        httpOnly: true,
        secure: process.env.NODE_ENV === "production",
        sameSite: "strict",
        path: "/",
        maxAge: 60 * 60 * 24 * 30, // 30 days
      });
    }

    return res;
  } catch (err) {
    console.error("[APPROVE_TEACHER_ERROR]", err);
    return NextResponse.json({ error: "Internal server error" }, { status: 500 });
  }
}
