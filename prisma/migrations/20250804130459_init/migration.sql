/*
  Warnings:

  - You are about to drop the column `className` on the `ClassDivision` table. All the data in the column will be lost.
  - You are about to drop the column `subject` on the `LearningResource` table. All the data in the column will be lost.
  - You are about to drop the column `questions` on the `Paper` table. All the data in the column will be lost.
  - You are about to drop the column `subject` on the `Paper` table. All the data in the column will be lost.
  - You are about to drop the column `subject` on the `Result` table. All the data in the column will be lost.
  - The `status` column on the `Result` table would be dropped and recreated. This will lead to data loss if there is data in the column.
  - You are about to drop the column `result_ids` on the `YearlyReport` table. All the data in the column will be lost.
  - You are about to drop the `ClassSubjectAssignment` table. If the table is not empty, all the data it contains will be lost.
  - A unique constraint covering the columns `[classId,division,instituteId]` on the table `ClassDivision` will be added. If there are existing duplicate values, this will fail.
  - A unique constraint covering the columns `[student_id,year]` on the table `YearlyReport` will be added. If there are existing duplicate values, this will fail.
  - Added the required column `classId` to the `ClassDivision` table without a default value. This is not possible if the table is not empty.
  - Added the required column `subject_id` to the `LearningResource` table without a default value. This is not possible if the table is not empty.
  - Added the required column `updated_at` to the `Notification` table without a default value. This is not possible if the table is not empty.
  - Changed the type of `role` on the `Notification` table. No cast exists, the column would be dropped and recreated, which cannot be done if there is data, since the column is required.
  - Added the required column `classDivisionId` to the `Paper` table without a default value. This is not possible if the table is not empty.
  - Added the required column `subject_id` to the `Paper` table without a default value. This is not possible if the table is not empty.
  - Added the required column `subject_id` to the `Result` table without a default value. This is not possible if the table is not empty.
  - Changed the type of `status` on the `Transaction` table. No cast exists, the column would be dropped and recreated, which cannot be done if there is data, since the column is required.

*/
-- CreateEnum
CREATE TYPE "public"."UserRole" AS ENUM ('Admin', 'Teacher', 'Student');

-- CreateEnum
CREATE TYPE "public"."PaymentStatus" AS ENUM ('Pending', 'Success', 'Failed');

-- CreateEnum
CREATE TYPE "public"."NotificationType" AS ENUM ('General', 'Result', 'Paper', 'Class', 'ClassDivision', 'Institute', 'Transaction');

-- DropForeignKey
ALTER TABLE "public"."Admin" DROP CONSTRAINT "Admin_institute_id_fkey";

-- DropForeignKey
ALTER TABLE "public"."ClassDivision" DROP CONSTRAINT "ClassDivision_instituteId_fkey";

-- DropForeignKey
ALTER TABLE "public"."ClassSubjectAssignment" DROP CONSTRAINT "ClassSubjectAssignment_classDivisionId_fkey";

-- DropForeignKey
ALTER TABLE "public"."ClassSubjectAssignment" DROP CONSTRAINT "ClassSubjectAssignment_teacher_id_fkey";

-- DropForeignKey
ALTER TABLE "public"."FeedbackOverrideLog" DROP CONSTRAINT "FeedbackOverrideLog_result_id_fkey";

-- DropForeignKey
ALTER TABLE "public"."FeedbackOverrideLog" DROP CONSTRAINT "FeedbackOverrideLog_teacher_id_fkey";

-- DropForeignKey
ALTER TABLE "public"."Paper" DROP CONSTRAINT "Paper_teacher_id_fkey";

-- DropForeignKey
ALTER TABLE "public"."Result" DROP CONSTRAINT "Result_classDivisionId_fkey";

-- DropForeignKey
ALTER TABLE "public"."Result" DROP CONSTRAINT "Result_paper_id_fkey";

-- DropForeignKey
ALTER TABLE "public"."Result" DROP CONSTRAINT "Result_student_id_fkey";

-- DropForeignKey
ALTER TABLE "public"."Result" DROP CONSTRAINT "Result_teacher_id_fkey";

-- DropForeignKey
ALTER TABLE "public"."Student" DROP CONSTRAINT "Student_classDivisionId_fkey";

-- DropForeignKey
ALTER TABLE "public"."Student" DROP CONSTRAINT "Student_institute_id_fkey";

-- DropForeignKey
ALTER TABLE "public"."Teacher" DROP CONSTRAINT "Teacher_institute_id_fkey";

-- DropForeignKey
ALTER TABLE "public"."Transaction" DROP CONSTRAINT "Transaction_institute_id_fkey";

-- DropForeignKey
ALTER TABLE "public"."YearlyReport" DROP CONSTRAINT "YearlyReport_student_id_fkey";

-- DropIndex
DROP INDEX "public"."ClassDivision_className_division_instituteId_key";

-- AlterTable
ALTER TABLE "public"."ClassDivision" DROP COLUMN "className",
ADD COLUMN     "classId" TEXT NOT NULL;

-- AlterTable
ALTER TABLE "public"."LearningResource" DROP COLUMN "subject",
ADD COLUMN     "subject_id" TEXT NOT NULL;

-- AlterTable
ALTER TABLE "public"."Notification" ADD COLUMN     "deleted_at" TIMESTAMP(3),
ADD COLUMN     "type" "public"."NotificationType",
ADD COLUMN     "updated_at" TIMESTAMP(3) NOT NULL,
DROP COLUMN "role",
ADD COLUMN     "role" "public"."UserRole" NOT NULL;

-- AlterTable
ALTER TABLE "public"."Paper" DROP COLUMN "questions",
DROP COLUMN "subject",
ADD COLUMN     "classDivisionId" TEXT NOT NULL,
ADD COLUMN     "subject_id" TEXT NOT NULL;

-- AlterTable
ALTER TABLE "public"."Result" DROP COLUMN "subject",
ADD COLUMN     "subject_id" TEXT NOT NULL,
ADD COLUMN     "yearly_report_id" TEXT,
DROP COLUMN "status",
ADD COLUMN     "status" "public"."ResultStatus" NOT NULL DEFAULT 'Pending';

-- AlterTable
ALTER TABLE "public"."Student" ADD COLUMN     "deleted_at" TIMESTAMP(3);

-- AlterTable
ALTER TABLE "public"."Teacher" ADD COLUMN     "deleted_at" TIMESTAMP(3);

-- AlterTable
ALTER TABLE "public"."Transaction" DROP COLUMN "status",
ADD COLUMN     "status" "public"."PaymentStatus" NOT NULL;

-- AlterTable
ALTER TABLE "public"."YearlyReport" DROP COLUMN "result_ids";

-- DropTable
DROP TABLE "public"."ClassSubjectAssignment";

-- CreateTable
CREATE TABLE "public"."PaperQuestion" (
    "id" TEXT NOT NULL,
    "paperId" TEXT NOT NULL,
    "mainQuestionNumber" INTEGER NOT NULL,
    "subQuestionNumber" TEXT NOT NULL,
    "minMarks" INTEGER NOT NULL,
    "maxMarks" INTEGER NOT NULL,
    "answer" TEXT NOT NULL,
    "answerFileUrl" TEXT,

    CONSTRAINT "PaperQuestion_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "public"."Class" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "instituteId" TEXT NOT NULL,

    CONSTRAINT "Class_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "public"."Subject" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "instituteId" TEXT NOT NULL,

    CONSTRAINT "Subject_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "PaperQuestion_paperId_mainQuestionNumber_subQuestionNumber_key" ON "public"."PaperQuestion"("paperId", "mainQuestionNumber", "subQuestionNumber");

-- CreateIndex
CREATE UNIQUE INDEX "Class_name_instituteId_key" ON "public"."Class"("name", "instituteId");

-- CreateIndex
CREATE UNIQUE INDEX "Subject_name_instituteId_key" ON "public"."Subject"("name", "instituteId");

-- CreateIndex
CREATE UNIQUE INDEX "ClassDivision_classId_division_instituteId_key" ON "public"."ClassDivision"("classId", "division", "instituteId");

-- CreateIndex
CREATE INDEX "LearningResource_subject_id_idx" ON "public"."LearningResource"("subject_id");

-- CreateIndex
CREATE INDEX "Notification_user_id_idx" ON "public"."Notification"("user_id");

-- CreateIndex
CREATE INDEX "Paper_subject_id_idx" ON "public"."Paper"("subject_id");

-- CreateIndex
CREATE INDEX "Result_status_idx" ON "public"."Result"("status");

-- CreateIndex
CREATE INDEX "Result_subject_id_idx" ON "public"."Result"("subject_id");

-- CreateIndex
CREATE INDEX "Result_yearly_report_id_idx" ON "public"."Result"("yearly_report_id");

-- CreateIndex
CREATE INDEX "Student_roll_number_idx" ON "public"."Student"("roll_number");

-- CreateIndex
CREATE UNIQUE INDEX "YearlyReport_student_id_year_key" ON "public"."YearlyReport"("student_id", "year");

-- AddForeignKey
ALTER TABLE "public"."Admin" ADD CONSTRAINT "Admin_institute_id_fkey" FOREIGN KEY ("institute_id") REFERENCES "public"."Institute"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "public"."Teacher" ADD CONSTRAINT "Teacher_institute_id_fkey" FOREIGN KEY ("institute_id") REFERENCES "public"."Institute"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "public"."Student" ADD CONSTRAINT "Student_classDivisionId_fkey" FOREIGN KEY ("classDivisionId") REFERENCES "public"."ClassDivision"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "public"."Student" ADD CONSTRAINT "Student_institute_id_fkey" FOREIGN KEY ("institute_id") REFERENCES "public"."Institute"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "public"."Result" ADD CONSTRAINT "Result_student_id_fkey" FOREIGN KEY ("student_id") REFERENCES "public"."Student"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "public"."Result" ADD CONSTRAINT "Result_paper_id_fkey" FOREIGN KEY ("paper_id") REFERENCES "public"."Paper"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "public"."Result" ADD CONSTRAINT "Result_teacher_id_fkey" FOREIGN KEY ("teacher_id") REFERENCES "public"."Teacher"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "public"."Result" ADD CONSTRAINT "Result_subject_id_fkey" FOREIGN KEY ("subject_id") REFERENCES "public"."Subject"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "public"."Result" ADD CONSTRAINT "Result_classDivisionId_fkey" FOREIGN KEY ("classDivisionId") REFERENCES "public"."ClassDivision"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "public"."Result" ADD CONSTRAINT "Result_yearly_report_id_fkey" FOREIGN KEY ("yearly_report_id") REFERENCES "public"."YearlyReport"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "public"."Paper" ADD CONSTRAINT "Paper_subject_id_fkey" FOREIGN KEY ("subject_id") REFERENCES "public"."Subject"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "public"."Paper" ADD CONSTRAINT "Paper_teacher_id_fkey" FOREIGN KEY ("teacher_id") REFERENCES "public"."Teacher"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "public"."Paper" ADD CONSTRAINT "Paper_classDivisionId_fkey" FOREIGN KEY ("classDivisionId") REFERENCES "public"."ClassDivision"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "public"."PaperQuestion" ADD CONSTRAINT "PaperQuestion_paperId_fkey" FOREIGN KEY ("paperId") REFERENCES "public"."Paper"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "public"."YearlyReport" ADD CONSTRAINT "YearlyReport_student_id_fkey" FOREIGN KEY ("student_id") REFERENCES "public"."Student"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "public"."Transaction" ADD CONSTRAINT "Transaction_institute_id_fkey" FOREIGN KEY ("institute_id") REFERENCES "public"."Institute"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "public"."Class" ADD CONSTRAINT "Class_instituteId_fkey" FOREIGN KEY ("instituteId") REFERENCES "public"."Institute"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "public"."ClassDivision" ADD CONSTRAINT "ClassDivision_classId_fkey" FOREIGN KEY ("classId") REFERENCES "public"."Class"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "public"."ClassDivision" ADD CONSTRAINT "ClassDivision_instituteId_fkey" FOREIGN KEY ("instituteId") REFERENCES "public"."Institute"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "public"."FeedbackOverrideLog" ADD CONSTRAINT "FeedbackOverrideLog_question_id_fkey" FOREIGN KEY ("question_id") REFERENCES "public"."PaperQuestion"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "public"."FeedbackOverrideLog" ADD CONSTRAINT "FeedbackOverrideLog_result_id_fkey" FOREIGN KEY ("result_id") REFERENCES "public"."Result"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "public"."FeedbackOverrideLog" ADD CONSTRAINT "FeedbackOverrideLog_teacher_id_fkey" FOREIGN KEY ("teacher_id") REFERENCES "public"."Teacher"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "public"."Subject" ADD CONSTRAINT "Subject_instituteId_fkey" FOREIGN KEY ("instituteId") REFERENCES "public"."Institute"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "public"."LearningResource" ADD CONSTRAINT "LearningResource_subject_id_fkey" FOREIGN KEY ("subject_id") REFERENCES "public"."Subject"("id") ON DELETE CASCADE ON UPDATE CASCADE;
