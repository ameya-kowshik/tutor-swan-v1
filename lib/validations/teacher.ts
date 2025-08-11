// lib/validations/teacher.ts

import { z } from "zod";

export const teacherSignupSchema = z.object({
  name: z
    .string()
    .min(2, "Name must be at least 2 characters")
    .max(50, "Name must be under 50 characters")
    .regex(/^[a-zA-Z\s.'-]+$/, "Name contains invalid characters"),

  email: z
    .string()
    .email("Invalid email format")
    .max(100, "Email must be under 100 characters"),

  password: z
    .string()
    .min(8, "Password must be at least 8 characters")
    .max(100, "Password too long")
    .regex(/[a-z]/, "Password must contain at least one lowercase letter")
    .regex(/[A-Z]/, "Password must contain at least one uppercase letter")
    .regex(/[0-9]/, "Password must contain at least one number")
    .regex(/[^a-zA-Z0-9]/, "Password must contain at least one special character"),

  instituteCode: z
    .string()
    .min(2, "Institute code must be at least 2 characters")
    .max(30, "Institute code too long")
    .trim(),
});

export type TeacherSignupInput = z.infer<typeof teacherSignupSchema>;
