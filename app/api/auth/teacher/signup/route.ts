// // app/api/teacher/signup/route.ts
// import { NextRequest, NextResponse } from "next/server";
// import { prisma } from "@/lib/prisma";
// import { randomInt } from "crypto";
// import bcrypt from "bcryptjs";
// import { transporter } from "@/lib/nodemailer";

// export async function POST(req: NextRequest) {
//   try {
//     const body = await req.json();
//     const { name, email, password, instituteCode } = body;

//     if (!name || !email || !password || !instituteCode) {
//       return NextResponse.json({ error: "Missing required fields" }, { status: 400 });
//     }

//     // Email format check
//     const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
//     if (!emailRegex.test(email)) {
//       return NextResponse.json({ error: "Invalid email format" }, { status: 400 });
//     }

//     // Check if institute exists and is activated
//     const institute = await prisma.institute.findUnique({
//       where: { code: instituteCode },
//     });

//     if (!institute) {
//         return NextResponse.json({ error: "Institute not found" }, { status: 404 });
//         }

//         // Step 2: Get the admin associated with the institute
//     const admin = await prisma.admin.findFirst({
//         where: { institute_id: institute.id },
//         });

//     if (!admin || !admin.is_activated) {
//         return NextResponse.json({ error: "Institute not activated yet" }, { status: 403 });
//         }

//     // Check if email already registered
//     const existingTeacher = await prisma.teacher.findUnique({
//       where: { email },
//     });

//     if (existingTeacher) {
//       return NextResponse.json({ error: "Email already registered" }, { status: 409 });
//     }

//     // Generate OTP and hash password
//     const otp = randomInt(100000, 999999).toString();
//     const hashedPassword = await bcrypt.hash(password, 10);

//     // Store OTP and teacher data in otpToken
//     await prisma.otpToken.create({
//       data: {
//         email,
//         otp,
//         expiresAt: new Date(Date.now() + 10 * 60 * 1000),
//         meta: {
//           name,
//           hashedPassword,
//           instituteId: institute.id,
//           role: "TEACHER",
//         },
//       },
//     });

//     // Send OTP via email
//     await transporter.sendMail({
//       from: process.env.FROM_EMAIL,
//       to: email,
//       subject: "Your OTP for Tutor Swan Signup (Teacher)",
//       html: `<p>Hello ${name},</p>
//             <p>Your OTP is: <strong>${otp}</strong></p>
//             <p>This OTP is valid for 10 minutes.</p>`,
//     });

//     return NextResponse.json({ success: true, message: "OTP sent to email" });
//   } catch (error) {
//     console.error("Teacher signup error:", error);
//     return NextResponse.json({ error: "Internal Server Error" }, { status: 500 });
//   }
// }

// app/api/teacher/signup/route.ts

import { NextRequest, NextResponse } from "next/server";
import { prisma } from "@/lib/prisma";
import { randomInt } from "crypto";
import bcrypt from "bcryptjs";
import { transporter } from "@/lib/nodemailer";
import { teacherSignupSchema } from "@/lib/validations/teacher";

export async function POST(req: NextRequest) {
  try {
    const body = await req.json();

    // Validate input using Zod
    const parsed = teacherSignupSchema.safeParse(body);
    if (!parsed.success) {
      const errors = parsed.error.flatten().fieldErrors;
      return NextResponse.json({ error: "Validation failed", details: errors }, { status: 400 });
    }

    const { name, email, password, instituteCode } = parsed.data;

    // Check if institute exists and is activated
    const institute = await prisma.institute.findUnique({
      where: { code: instituteCode },
    });

    if (!institute) {
      return NextResponse.json({ error: "Institute not found" }, { status: 404 });
    }

    const admin = await prisma.admin.findFirst({
      where: { institute_id: institute.id },
    });

    if (!admin || !admin.is_activated) {
      return NextResponse.json({ error: "Institute not activated yet" }, { status: 403 });
    }

    // Check if teacher already exists
    const existingTeacher = await prisma.teacher.findUnique({
      where: { email },
    });

    if (existingTeacher) {
      return NextResponse.json({ error: "Email already registered" }, { status: 409 });
    }

    // Generate OTP and hash password
    const otp = randomInt(100000, 999999).toString();
    const hashedPassword = await bcrypt.hash(password, 10);

    // Store OTP + metadata in otpToken table
    await prisma.otpToken.create({
      data: {
        email,
        otp,
        expiresAt: new Date(Date.now() + 10 * 60 * 1000), // 10 min expiry
        meta: {
          name,
          hashedPassword,
          instituteId: institute.id,
          role: "TEACHER",
        },
      },
    });

    // Send OTP via email
    await transporter.sendMail({
      from: process.env.FROM_EMAIL,
      to: email,
      subject: "Your OTP for Tutor Swan Signup (Teacher)",
      html: `
        <p>Hello ${name},</p>
        <p>Your OTP is: <strong>${otp}</strong></p>
        <p>This OTP is valid for 10 minutes.</p>
      `,
    });

    return NextResponse.json({ success: true, message: "OTP sent to email" });
  } catch (error) {
    console.error("Teacher signup error:", error);
    return NextResponse.json({ error: "Internal Server Error" }, { status: 500 });
  }
}
