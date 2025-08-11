/*
  Warnings:

  - You are about to drop the column `class_name` on the `ClassSubjectAssignment` table. All the data in the column will be lost.
  - You are about to drop the column `division` on the `ClassSubjectAssignment` table. All the data in the column will be lost.
  - You are about to drop the column `class_name` on the `Result` table. All the data in the column will be lost.
  - You are about to drop the column `division` on the `Result` table. All the data in the column will be lost.
  - You are about to drop the column `class_name` on the `Student` table. All the data in the column will be lost.
  - You are about to drop the column `division` on the `Student` table. All the data in the column will be lost.
  - A unique constraint covering the columns `[teacher_id,subject,classDivisionId]` on the table `ClassSubjectAssignment` will be added. If there are existing duplicate values, this will fail.
  - Added the required column `classDivisionId` to the `ClassSubjectAssignment` table without a default value. This is not possible if the table is not empty.
  - Added the required column `classDivisionId` to the `Result` table without a default value. This is not possible if the table is not empty.
  - Added the required column `classDivisionId` to the `Student` table without a default value. This is not possible if the table is not empty.

*/
-- DropIndex
DROP INDEX "public"."ClassSubjectAssignment_teacher_id_class_name_subject_divisi_key";

-- DropIndex
DROP INDEX "public"."Result_class_name_division_idx";

-- DropIndex
DROP INDEX "public"."Student_institute_id_class_name_division_idx";

-- AlterTable
ALTER TABLE "public"."ClassSubjectAssignment" DROP COLUMN "class_name",
DROP COLUMN "division",
ADD COLUMN     "classDivisionId" TEXT NOT NULL;

-- AlterTable
ALTER TABLE "public"."Result" DROP COLUMN "class_name",
DROP COLUMN "division",
ADD COLUMN     "classDivisionId" TEXT NOT NULL;

-- AlterTable
ALTER TABLE "public"."Student" DROP COLUMN "class_name",
DROP COLUMN "division",
ADD COLUMN     "classDivisionId" TEXT NOT NULL;

-- CreateTable
CREATE TABLE "public"."ClassDivision" (
    "id" TEXT NOT NULL,
    "className" TEXT NOT NULL,
    "division" TEXT NOT NULL,
    "instituteId" TEXT NOT NULL,

    CONSTRAINT "ClassDivision_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "ClassDivision_className_division_instituteId_key" ON "public"."ClassDivision"("className", "division", "instituteId");

-- CreateIndex
CREATE UNIQUE INDEX "ClassSubjectAssignment_teacher_id_subject_classDivisionId_key" ON "public"."ClassSubjectAssignment"("teacher_id", "subject", "classDivisionId");

-- CreateIndex
CREATE INDEX "Result_classDivisionId_idx" ON "public"."Result"("classDivisionId");

-- CreateIndex
CREATE INDEX "Student_institute_id_classDivisionId_idx" ON "public"."Student"("institute_id", "classDivisionId");

-- AddForeignKey
ALTER TABLE "public"."Student" ADD CONSTRAINT "Student_classDivisionId_fkey" FOREIGN KEY ("classDivisionId") REFERENCES "public"."ClassDivision"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "public"."Result" ADD CONSTRAINT "Result_classDivisionId_fkey" FOREIGN KEY ("classDivisionId") REFERENCES "public"."ClassDivision"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "public"."ClassDivision" ADD CONSTRAINT "ClassDivision_instituteId_fkey" FOREIGN KEY ("instituteId") REFERENCES "public"."Institute"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "public"."ClassSubjectAssignment" ADD CONSTRAINT "ClassSubjectAssignment_classDivisionId_fkey" FOREIGN KEY ("classDivisionId") REFERENCES "public"."ClassDivision"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
