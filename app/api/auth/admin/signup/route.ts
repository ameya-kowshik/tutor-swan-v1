// import { NextRequest, NextResponse } from "next/server";
// import { prisma } from "@/lib/prisma";
// import { randomInt } from "crypto";
// import bcrypt from "bcryptjs";
// import { transporter } from "@/lib/nodemailer";
// import { adminSignupSchema } from "@/lib/validations/admin";

// export async function POST(req: NextRequest) {
//   try {
//     const body = await req.json();

//     const parsed = adminSignupSchema.safeParse(body);
//     if (!parsed.success) 
//       return NextResponse.json(
//         { error: parsed.error.flatten().fieldErrors },
//         { status: 400 }
//       );
    

//     const { name, email, code, plan, password, instituteName, studentsAllowed, address, instituteType } = parsed.data;

//     // Check if email is already registered
//     const existingAdmin = await prisma.admin.findUnique({ where: { email } });
//     if (existingAdmin) {
//       return NextResponse.json({ error: "Email already registered" }, { status: 400 });
//     }

//     // Generate 6-digit OTP
//     const otp = randomInt(100000, 999999).toString();

//     // Hash password
//     const hashedPassword = await bcrypt.hash(password, 10);

//     // Store OTP + signup info as JSON
//     await prisma.otpToken.create({
//       data: {
//         email,
//         otp: otp,
//         expiresAt: new Date(Date.now() + 10 * 60 * 1000), // 10 mins expiry
//         meta: {
//           name,
//           hashedPassword,
//           code,
//           plan,
//           address,
//           instituteName,
//           studentsAllowed: parseInt(studentsAllowed.toString(), 10),
//           instituteEmail: email,
//           instituteType
//         },
//       },
//     });

//     await transporter.sendMail({
//       from: process.env.FROM_EMAIL,
//       to: email,
//       subject: "Your OTP for Tutor Swan Signup",
//       html: `<p>Hello ${name},</p>
//             <p>Your OTP is: <strong>${otp}</strong></p>
//             <p>This OTP is valid for 10 minutes.</p>`,
//     });

//     return NextResponse.json({ success: true, message: "OTP sent to email" });

//   } catch (error) {
//     console.error("Signup error:", error);
//     return NextResponse.json({ error: "Internal Server Error" }, { status: 500 });
//   }
// }


import { NextRequest, NextResponse } from "next/server";
import { prisma } from "@/lib/prisma";
import { randomInt } from "crypto";
import bcrypt from "bcryptjs";
import { transporter } from "@/lib/nodemailer";
import { adminSignupSchema } from "@/lib/validations/admin";

export async function POST(req: NextRequest) {
  try {
    const body = await req.json();
    const parsed = adminSignupSchema.safeParse(body);

    if (!parsed.success) {
      return NextResponse.json(
        { error: parsed.error.flatten().fieldErrors },
        { status: 400 }
      );
    }

    const {
      name,
      email,
      code,
      plan,
      password,
      instituteName,
      studentsAllowed,
      address,
      instituteType
    } = parsed.data;

    const existingAdmin = await prisma.admin.findUnique({ where: { email } });
    if (existingAdmin) {
      return NextResponse.json({ error: "Email already registered" }, { status: 400 });
    }

    // Hash the password
    const hashedPassword = await bcrypt.hash(password, 10);

    // 1️⃣ Create the Admin record
    const admin = await prisma.admin.create({
      data: {
        name,
        email,
        password: hashedPassword,
        emailVerified: false,
        institute_id: "", // Will be set later after institute is created
      },
    });

    // 2️⃣ Generate OTP
    const otp = randomInt(100000, 999999).toString();

    // 3️⃣ Store OTP with institute data in meta
    await prisma.otpToken.create({
      data: {
        email,
        otp,
        expiresAt: new Date(Date.now() + 10 * 60 * 1000), // 10 minutes expiry
        meta: {
          adminId: admin.id,
          name,
          code,
          plan,
          address,
          instituteName,
          studentsAllowed: parseInt(studentsAllowed.toString(), 10),
          instituteEmail: email,
          instituteType,
        },
      },
    });

    // 4️⃣ Send OTP email
    await transporter.sendMail({
      from: process.env.FROM_EMAIL!,
      to: email,
      subject: "Your OTP for Tutor Swan Signup",
      html: `
        <p>Hello ${name},</p>
        <p>Your OTP is: <strong>${otp}</strong></p>
        <p>This OTP is valid for 10 minutes.</p>
      `,
    });

    return NextResponse.json({ success: true, message: "OTP sent to email" });

  } catch (error) {
    console.error("Admin signup error:", error);
    return NextResponse.json({ error: "Internal Server Error" }, { status: 500 });
  }
}
