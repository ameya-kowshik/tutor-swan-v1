// app/api/admin/resend-otp/route.ts
import { NextRequest, NextResponse } from "next/server";
import { prisma } from "@/lib/prisma";
import { transporter } from "@/lib/nodemailer";
import { randomInt } from "crypto";

export async function POST(req: NextRequest) {
  try {
    const { email } = await req.json();
    if (!email) {
      return NextResponse.json({ error: "Email is required" }, { status: 400 });
    }

    // Find the latest unused and unexpired OTP record
    const existingOTP = await prisma.otpToken.findFirst({
      where: {
        email,
        used: false,
        expiresAt: { gt: new Date() },
      },
      orderBy: { createdAt: "desc" },
    });

    

    if (!existingOTP) {
      return NextResponse.json({ error: "No existing OTP request found. Please sign up again." }, { status: 404 });
    }

    if (!existingOTP.meta) {
        throw new Error("Missing OTP metadata. Please restart signup.");
      }

    const meta=existingOTP.meta as {
        name:string;
        hashedPassword:string;
        instituteName:string;
        studentsAllowed:number;
        code:string;
        plan:string;
        address:string;
        instituteEmail:string;
        
    }

    if(!meta.name || !meta.hashedPassword || !meta.instituteName || !meta.studentsAllowed || !meta.code || !meta.plan || !meta.address || !meta.instituteEmail){
        throw new Error("Invalid OTP metadata. Please restart signup.");
    }

    const newOtp = randomInt(100000, 999999).toString();
    const expiresAt = new Date(Date.now() + 10 * 60 * 1000); // 10 minutes

    // Optional: Invalidate the previous OTP
    await prisma.otpToken.update({
      where: { id: existingOTP.id },
      data: { used: true },
    });

    // Create a new OTP token with same meta
    await prisma.otpToken.create({
      data: {
        email,
        otp: newOtp,
        expiresAt,
        meta: existingOTP.meta,
      },
    });

    await transporter.sendMail({
      from: process.env.FROM_EMAIL!,
      to: email,
      subject: "Your OTP for Tutor Swan Signup (Resent)",
      html: `<p>Hello,</p>
             <p>Your new OTP is: <strong>${newOtp}</strong></p>
             <p>This OTP is valid for 10 minutes.</p>`,
    });

    return NextResponse.json({ success: true, message: "New OTP sent to email" });

  } catch (error) {
    console.error("Resend OTP error:", error);
    return NextResponse.json({ error: "Internal Server Error" }, { status: 500 });
  }
}
