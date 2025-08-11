// lib/validations/admin.ts
import { z } from "zod";

export const adminSignupSchema = z.object({
  name: z
  .string()
  .min(1, "Name is required"),

  email: z
  .string()
  .email("Invalid email format"),

   code: z
  .string()
  .min(4, { message: "Institute code must be at least 4 characters" })
  .max(20, { message: "Institute code must be at most 20 characters" })
  .regex(/^[a-zA-Z0-9_-]+$/, {
    message: "Institute code can only contain letters, numbers, hyphens, and underscores",
  }),

  plan: z
  .enum(["basic", "standard", "premium"]),

  password: z
    .string()
    .min(8)
    .regex(
      /^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[\W_])/,
      "Password must include uppercase, lowercase, number, and special character"
    ),
  instituteName: z.string().min(1, "Institute name is required"),
  instituteType: z.enum(["SCHOOL", "COLLEGE"], {
    message: "Institute type is required",
  }),
  studentsAllowed: z
    .union([z.string(), z.number()])
    .transform((val) => Number(val))
    .refine((val) => !isNaN(val), "Invalid number of students"),
  address: z.string().min(1, "Address is required"),
});

// lib/validations/admin.ts


export const adminVerifyOTPSchema = z.object({
  email: z.string().email("Invalid email"),
  otp: z.string().regex(/^\d{6}$/, "OTP must be a 6-digit number"),
});

