import { NextRequest, NextResponse } from "next/server";
import { prisma } from "@/lib/prisma";
import { transporter } from "@/lib/nodemailer";
import { z } from "zod";
import { UserStatus } from "@prisma/client";

// 1. Zod schema for request body
const teacherOtpVerificationSchema = z.object({
  email: z.string().email(),
  otp: z.string().length(6).regex(/^\d+$/, "OTP must be 6 digits"),
});

// 2. Define the expected metadata structure
type TeacherMeta = {
  name: string;
  hashedPassword: string;
  instituteId: string;
};

// 3. Type guard for metadata validation
function isValidTeacherMeta(meta: any): meta is TeacherMeta {
  return (
    typeof meta === "object" &&
    typeof meta.name === "string" &&
    typeof meta.hashedPassword === "string" &&
    typeof meta.instituteId === "string"
  );
}

export async function POST(req: NextRequest) {
  try {
    const body = await req.json();

    // Validate request body
    const parsed = teacherOtpVerificationSchema.safeParse(body);
    if (!parsed.success) {
      const errors = parsed.error.flatten().fieldErrors;
      return NextResponse.json({ error: "Validation failed", details: errors }, { status: 400 });
    }

    const { email, otp } = parsed.data;

    // Check OTP record
    const otpRecord = await prisma.otpToken.findFirst({
      where: {
        email,
        otp,
        used: false,
        expiresAt: { gt: new Date() },
      },
    });

    if (!otpRecord) {
      return NextResponse.json({ error: "Invalid or expired OTP" }, { status: 400 });
    }

    // Parse and validate metadata
    const metaRaw = typeof otpRecord.meta === "string" ? JSON.parse(otpRecord.meta) : otpRecord.meta;
    if (!isValidTeacherMeta(metaRaw)) {
      return NextResponse.json({ error: "Invalid OTP metadata" }, { status: 500 });
    }

    const { name, hashedPassword, instituteId } = metaRaw;

    // Check if institute still exists
    const institute = await prisma.institute.findUnique({ where: { id: instituteId } });
    if (!institute) {
      return NextResponse.json({ error: "Institute not found" }, { status: 400 });
    }

    // Prevent duplicate registration
    const existingTeacher = await prisma.teacher.findUnique({ where: { email } });
    if (existingTeacher) {
      return NextResponse.json({ error: "Teacher already exists" }, { status: 409 });
    }

    // Create teacher
    await prisma.teacher.create({
      data: {
        name,
        email,
        password: hashedPassword,
        institute_id: instituteId,
        status: UserStatus.PENDING_APPROVAL
      },
    });

    // Send confirmation email
    await transporter.sendMail({
      from: process.env.FROM_EMAIL!,
      to: email,
      subject: "Welcome to Tutor Swan 🎉",
      html: `
        <p>Hi ${name},</p>
        <p>Your teacher account is now active at your institute.</p>
        <p>You can log in and begin assigning and evaluating student assessments.</p>
        <p>– The Tutor Swan Team</p>
      `,
    });

    // Mark OTP as used
    await prisma.otpToken.update({
      where: { id: otpRecord.id },
      data: { used: true },
    });

    return NextResponse.json({ success: true, message: "Teacher account created successfully." });
  } catch (error) {
    console.error("Teacher OTP verification error:", error);
    return NextResponse.json({ error: "Internal Server Error" }, { status: 500 });
  }
}
