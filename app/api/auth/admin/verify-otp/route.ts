import { prisma } from "@/lib/prisma";
import { NextRequest, NextResponse } from "next/server";
import { z } from "zod";
import { adminStatus } from "@prisma/client";

const otpVerificationSchema = z.object({
  email: z.string().email(),
  otp: z.string().length(6)
});

export async function POST(req: NextRequest) {
  try {
    const body = await req.json();
    const parsed = otpVerificationSchema.safeParse(body);

    if (!parsed.success) {
      return NextResponse.json(
        { error: parsed.error.flatten().fieldErrors },
        { status: 400 }
      );
    }

    const { email, otp } = parsed.data;

    // 1️⃣ Find OTP token
    const otpToken = await prisma.otpToken.findFirst({ where: { email } });

    if (!otpToken || String(otpToken.otp).trim() !==  String(otp).trim()) {
      return NextResponse.json({ error: "Invalid OTP" }, { status: 400 });
    }

    if (otpToken.expiresAt < new Date()) {
      return NextResponse.json({ error: "OTP expired" }, { status: 400 });
    }

    const admin = await prisma.admin.findUnique({ where: { email } });

    if (!admin) {
      return NextResponse.json({ error: "Admin not found" }, { status: 404 });
    }

    // 2️⃣ Extract meta fields
    const {
      name,
      code,
      plan,
      address,
      instituteName,
      studentsAllowed,
      instituteType,
    } = otpToken.meta as any;

    // 3️⃣ Create institute
    const institute = await prisma.institute.create({
      data: {
        name: instituteName,
        code,
        address,
        plan,
        student_limit: studentsAllowed,
        email,
        type: instituteType,
        admin:{
          connect:{
            id: admin.id
          }
        },
      },
    });

    // 4️⃣ Update admin with instituteId and mark verified
    await prisma.admin.update({
      where: { id: admin.id },
      data: {
        emailVerified: true,
        institute_id: institute.id,
        status: adminStatus.PENDING_PAYMENT
      },
    });

    // 5️⃣ Delete the OTP record
    await prisma.otpToken.deleteMany({ where: { email } });

    return NextResponse.json({ success: true, message: "OTP verified, institute created." });

  } catch (error) {
    console.error("OTP verification error:", error);
    return NextResponse.json({ error: "Internal Server Error" }, { status: 500 });
  }
}
