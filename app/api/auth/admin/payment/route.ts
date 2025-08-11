// app/api/admin/payment/route.ts
import { NextRequest, NextResponse } from 'next/server';
import { prisma } from '@/lib/prisma';
import { adminStatus } from '@prisma/client';
import nodemailer from 'nodemailer';
import { transporter } from '@/lib/nodemailer';


type PaymentBody = {
  adminEmail: string;
  plan: string;
  studentsRegistered: number;
  amountPaid: number;
  paymentStatus?: string;
  paymentMethod?: string;
  paymentId: string;
};



export async function POST(req: NextRequest) {
  try {
    const body = await req.json();
    const {
      adminEmail,
      plan,
      studentsRegistered,
      amountPaid,
      paymentStatus,
      paymentMethod,
      paymentId
    } = body;

    // Get the institute for this admin
    const admin = await prisma.admin.findUnique({
      where: { email: adminEmail },
      include: { institute: true },
    });

    if (!admin || !admin.institute) {
      return NextResponse.json({ error: 'Admin not found' }, { status: 404 });
    }

    const instituteId = admin.institute.id;

    // Create a new transaction
    const transaction = await prisma.transaction.create({
      data: {
        payment_id: paymentId,
        institute_id: instituteId,
        plan,
        students_added: studentsRegistered,
        amount: amountPaid,
        status: paymentStatus || 'Success', // or 'Pending'
        method: paymentMethod || '',
      },
    });

    // Update the institute's tokens and amount paid
    await prisma.institute.update({
      where: { id: instituteId },
      data: {
        student_limit: {
          increment: studentsRegistered,
        },
        amount_paid: {
          increment: amountPaid,
        },
        plan,
      },
    });

    await prisma.admin.update({
    where: { email: adminEmail },
    data: {
      status : adminStatus.ACTIVE
    },
  });



  await transporter.sendMail({
    from: process.env.FROM_EMAIL,
    to: adminEmail,
    subject: "Successfully Paid",
    html: `<p>Hello ${admin.name},</p>
          <p>Your payment has been successfully received.</p>
          <p>Your institute <strong>${admin.institute.name}</strong> is now active.</p>
          <p>You can now begin using the platform fully!</p>
          <br/>
          <p>Thank you for choosing Tutor Swan!</p>
          <p>– The Tutor Swan Team</p>`
  });

    return NextResponse.json({ success: true, transaction });
  } catch (error) {
    console.error('Payment Error:', error);
    return NextResponse.json({ error: 'Something went wrong' }, { status: 500 });
  }
}
