-- CreateEnum
CREATE TYPE "public"."OtpType" AS ENUM ('SIGNUP', 'LOGIN', 'PASSWORD_RESET');

-- CreateEnum
CREATE TYPE "public"."UserStatus" AS ENUM ('Pending', 'Active', 'Inactive', 'Blocked');

-- CreateEnum
CREATE TYPE "public"."ResultStatus" AS ENUM ('Pending', 'Reviewed', 'Published');

-- CreateEnum
CREATE TYPE "public"."DifficultyLevel" AS ENUM ('Easy', 'Medium', 'Hard');

-- CreateTable
CREATE TABLE "public"."Admin" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "email" TEXT NOT NULL,
    "password" TEXT NOT NULL,
    "is_activated" BOOLEAN NOT NULL DEFAULT false,
    "institute_id" TEXT NOT NULL,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Admin_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "public"."Teacher" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "email" TEXT NOT NULL,
    "password" TEXT NOT NULL,
    "status" "public"."UserStatus" NOT NULL DEFAULT 'Pending',
    "institute_id" TEXT NOT NULL,
    "evaluations_count" INTEGER NOT NULL DEFAULT 0,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Teacher_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "public"."Student" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "email" TEXT NOT NULL,
    "password" TEXT NOT NULL,
    "class_name" TEXT NOT NULL,
    "division" TEXT NOT NULL,
    "roll_number" INTEGER NOT NULL,
    "status" "public"."UserStatus" NOT NULL DEFAULT 'Pending',
    "institute_id" TEXT NOT NULL,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Student_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "public"."Result" (
    "id" TEXT NOT NULL,
    "student_id" TEXT NOT NULL,
    "paper_id" TEXT NOT NULL,
    "teacher_id" TEXT NOT NULL,
    "subject" TEXT NOT NULL,
    "total_marks" INTEGER NOT NULL DEFAULT 0,
    "class_name" TEXT NOT NULL,
    "division" TEXT NOT NULL,
    "roll_number" INTEGER NOT NULL,
    "total_marks_obtained_final" INTEGER NOT NULL DEFAULT 0,
    "difficulty_level" TEXT NOT NULL,
    "questions" JSONB NOT NULL,
    "status" "public"."UserStatus" NOT NULL DEFAULT 'Pending',
    "grade" JSONB NOT NULL,
    "analytics" JSONB NOT NULL,
    "feedback" JSONB NOT NULL,
    "is_published" BOOLEAN NOT NULL DEFAULT false,
    "published_at" TIMESTAMP(3),
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Result_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "public"."Paper" (
    "id" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "subject" TEXT NOT NULL,
    "questions" JSONB NOT NULL,
    "teacher_id" TEXT NOT NULL,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Paper_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "public"."YearlyReport" (
    "id" TEXT NOT NULL,
    "student_id" TEXT NOT NULL,
    "year" INTEGER NOT NULL,
    "result_ids" TEXT[],

    CONSTRAINT "YearlyReport_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "public"."Institute" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "code" TEXT NOT NULL,
    "plan" TEXT NOT NULL,
    "address" TEXT NOT NULL,
    "email" TEXT NOT NULL,
    "amount_paid" DOUBLE PRECISION NOT NULL DEFAULT 0.0,
    "student_limit" INTEGER NOT NULL DEFAULT 0,
    "student_count" INTEGER NOT NULL DEFAULT 0,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Institute_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "public"."Transaction" (
    "id" TEXT NOT NULL,
    "institute_id" TEXT NOT NULL,
    "amount" DOUBLE PRECISION NOT NULL,
    "plan" TEXT NOT NULL,
    "students_added" INTEGER NOT NULL,
    "payment_id" TEXT NOT NULL,
    "method" TEXT NOT NULL,
    "status" TEXT NOT NULL,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Transaction_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "public"."OtpToken" (
    "id" TEXT NOT NULL,
    "email" TEXT NOT NULL,
    "otp" TEXT NOT NULL,
    "expiresAt" TIMESTAMP(3) NOT NULL,
    "used" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "meta" JSONB,

    CONSTRAINT "OtpToken_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "public"."Notification" (
    "id" TEXT NOT NULL,
    "user_id" TEXT NOT NULL,
    "role" TEXT NOT NULL,
    "content" TEXT NOT NULL,
    "is_read" BOOLEAN NOT NULL DEFAULT false,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Notification_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "public"."FeedbackOverrideLog" (
    "id" TEXT NOT NULL,
    "result_id" TEXT NOT NULL,
    "teacher_id" TEXT NOT NULL,
    "question_id" TEXT NOT NULL,
    "old_grade" JSONB NOT NULL,
    "new_grade" JSONB NOT NULL,
    "old_feedback" JSONB NOT NULL,
    "new_feedback" JSONB NOT NULL,
    "reason" TEXT,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "FeedbackOverrideLog_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "public"."ClassSubjectAssignment" (
    "id" TEXT NOT NULL,
    "teacher_id" TEXT NOT NULL,
    "class_name" TEXT NOT NULL,
    "subject" TEXT NOT NULL,
    "division" TEXT NOT NULL,

    CONSTRAINT "ClassSubjectAssignment_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "public"."LearningResource" (
    "id" TEXT NOT NULL,
    "topic" TEXT NOT NULL,
    "subject" TEXT NOT NULL,
    "url" TEXT NOT NULL,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "LearningResource_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "Admin_email_key" ON "public"."Admin"("email");

-- CreateIndex
CREATE INDEX "Admin_email_idx" ON "public"."Admin"("email");

-- CreateIndex
CREATE INDEX "Admin_institute_id_idx" ON "public"."Admin"("institute_id");

-- CreateIndex
CREATE UNIQUE INDEX "Teacher_email_key" ON "public"."Teacher"("email");

-- CreateIndex
CREATE INDEX "Teacher_email_idx" ON "public"."Teacher"("email");

-- CreateIndex
CREATE INDEX "Teacher_institute_id_idx" ON "public"."Teacher"("institute_id");

-- CreateIndex
CREATE UNIQUE INDEX "Student_email_key" ON "public"."Student"("email");

-- CreateIndex
CREATE INDEX "Student_email_idx" ON "public"."Student"("email");

-- CreateIndex
CREATE INDEX "Student_institute_id_class_name_division_idx" ON "public"."Student"("institute_id", "class_name", "division");

-- CreateIndex
CREATE UNIQUE INDEX "Student_roll_number_institute_id_key" ON "public"."Student"("roll_number", "institute_id");

-- CreateIndex
CREATE INDEX "Result_student_id_idx" ON "public"."Result"("student_id");

-- CreateIndex
CREATE INDEX "Result_paper_id_idx" ON "public"."Result"("paper_id");

-- CreateIndex
CREATE INDEX "Result_teacher_id_idx" ON "public"."Result"("teacher_id");

-- CreateIndex
CREATE INDEX "Result_status_idx" ON "public"."Result"("status");

-- CreateIndex
CREATE INDEX "Result_class_name_division_idx" ON "public"."Result"("class_name", "division");

-- CreateIndex
CREATE INDEX "Result_created_at_idx" ON "public"."Result"("created_at");

-- CreateIndex
CREATE INDEX "Paper_teacher_id_idx" ON "public"."Paper"("teacher_id");

-- CreateIndex
CREATE UNIQUE INDEX "Institute_code_key" ON "public"."Institute"("code");

-- CreateIndex
CREATE UNIQUE INDEX "Institute_email_key" ON "public"."Institute"("email");

-- CreateIndex
CREATE INDEX "Institute_email_idx" ON "public"."Institute"("email");

-- CreateIndex
CREATE INDEX "Institute_code_idx" ON "public"."Institute"("code");

-- CreateIndex
CREATE UNIQUE INDEX "ClassSubjectAssignment_teacher_id_class_name_subject_divisi_key" ON "public"."ClassSubjectAssignment"("teacher_id", "class_name", "subject", "division");

-- AddForeignKey
ALTER TABLE "public"."Admin" ADD CONSTRAINT "Admin_institute_id_fkey" FOREIGN KEY ("institute_id") REFERENCES "public"."Institute"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "public"."Teacher" ADD CONSTRAINT "Teacher_institute_id_fkey" FOREIGN KEY ("institute_id") REFERENCES "public"."Institute"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "public"."Student" ADD CONSTRAINT "Student_institute_id_fkey" FOREIGN KEY ("institute_id") REFERENCES "public"."Institute"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "public"."Result" ADD CONSTRAINT "Result_student_id_fkey" FOREIGN KEY ("student_id") REFERENCES "public"."Student"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "public"."Result" ADD CONSTRAINT "Result_paper_id_fkey" FOREIGN KEY ("paper_id") REFERENCES "public"."Paper"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "public"."Result" ADD CONSTRAINT "Result_teacher_id_fkey" FOREIGN KEY ("teacher_id") REFERENCES "public"."Teacher"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "public"."Paper" ADD CONSTRAINT "Paper_teacher_id_fkey" FOREIGN KEY ("teacher_id") REFERENCES "public"."Teacher"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "public"."YearlyReport" ADD CONSTRAINT "YearlyReport_student_id_fkey" FOREIGN KEY ("student_id") REFERENCES "public"."Student"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "public"."Transaction" ADD CONSTRAINT "Transaction_institute_id_fkey" FOREIGN KEY ("institute_id") REFERENCES "public"."Institute"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "public"."FeedbackOverrideLog" ADD CONSTRAINT "FeedbackOverrideLog_result_id_fkey" FOREIGN KEY ("result_id") REFERENCES "public"."Result"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "public"."FeedbackOverrideLog" ADD CONSTRAINT "FeedbackOverrideLog_teacher_id_fkey" FOREIGN KEY ("teacher_id") REFERENCES "public"."Teacher"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "public"."ClassSubjectAssignment" ADD CONSTRAINT "ClassSubjectAssignment_teacher_id_fkey" FOREIGN KEY ("teacher_id") REFERENCES "public"."Teacher"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
