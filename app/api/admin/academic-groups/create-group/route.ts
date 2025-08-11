import { NextRequest, NextResponse } from "next/server";
import { prisma } from "@/lib/prisma";
import { verifyRequestToken } from "@/lib/middleware/auth";
import { generateAcademicGroupLabel } from "@/utils/generateLabels";

export async function POST(req: NextRequest) {
  try {
    // 1️⃣ Authenticate admin using cookies
    const auth = await verifyRequestToken(req, ['admin']);
    
    if (!auth.valid) {
      return NextResponse.json({ error: auth.message }, { status: auth.status });
    }

    const adminId = auth.user!.sub;

    // 2️⃣ Get admin's institute
    const admin = await prisma.admin.findUnique({
      where: { id: adminId },
      include: { institute: true },
    });

    if (!admin || !admin.institute) {
      return NextResponse.json({ error: "Admin or institute not found" }, { status: 404 });
    }

    const { year, department, section } = await req.json();

    // 3️⃣ Validate based on institute type
    if (admin.institute.type === "SCHOOL") {
      if (!year || typeof year !== "number" || year < 1 || year > 12) {
        return NextResponse.json({ error: "Year must be between 1 and 12 for schools" }, { status: 400 });
      }
      if (department) {
        return NextResponse.json({ error: "Department is not applicable for schools" }, { status: 400 });
      }
      if (section && typeof section !== "string") {
        return NextResponse.json({ error: "Section must be a string" }, { status: 400 });
      }
    }

    if (admin.institute.type === "COLLEGE") {
      if (!year || typeof year !== "number" || year < 1 || year > 6) {
        return NextResponse.json({ error: "Year must be between 1 and 6 for colleges" }, { status: 400 });
      }
      if (!department || typeof department !== "string") {
        return NextResponse.json({ error: "Department is required for colleges" }, { status: 400 });
      }
      if (section && typeof section !== "string") {
        return NextResponse.json({ error: "Section must be a string" }, { status: 400 });
      }
    }

    // 4️⃣ Prevent duplicates
    const existingGroup = await prisma.academicGroup.findFirst({
      where: {
        year,
        department: department || null,
        section: section || null,
        instituteId: admin.institute.id,
      },
    });

    if (existingGroup) {
      return NextResponse.json({ error: "Academic group already exists" }, { status: 409 });
    }

    // 5️⃣ Create academic group
    const newGroup = await prisma.academicGroup.create({
      data: {
        year,
        department: department || null,        
        section: section || null,
        label: generateAcademicGroupLabel(admin.institute.type, year, department, section),
        instituteId: admin.institute.id,
      },
    });

    // 6️⃣ Handle token refresh if needed
    const response = NextResponse.json({ 
      message: "Academic group created successfully", 
      group: newGroup 
    }, { status: 201 });

    // Set new cookies if tokens were refreshed
    if (auth.newAccessToken) {
      response.cookies.set({
        name: 'access_token',
        value: auth.newAccessToken,
        httpOnly: true,
        secure: process.env.NODE_ENV === 'production',
        sameSite: 'strict',
        path: '/',
        maxAge: 15 * 60,
      });
    }

    if (auth.newRefreshToken) {
      response.cookies.set({
        name: 'refresh_token',
        value: auth.newRefreshToken,
        httpOnly: true,
        secure: process.env.NODE_ENV === 'production',
        sameSite: 'strict',
        path: '/',
        maxAge: 30 * 24 * 60 * 60,
      });
    }

    return response;

  } catch (error: any) {
    console.error("Error creating academic group:", error);
    return NextResponse.json({ error: "Internal server error" }, { status: 500 });
  }
}