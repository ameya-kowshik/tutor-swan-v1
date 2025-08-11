/*
  Warnings:

  - You are about to drop the column `classDivisionId` on the `Paper` table. All the data in the column will be lost.
  - You are about to drop the column `classDivisionId` on the `Result` table. All the data in the column will be lost.
  - You are about to drop the column `classDivisionId` on the `Student` table. All the data in the column will be lost.
  - You are about to drop the `Class` table. If the table is not empty, all the data it contains will be lost.
  - You are about to drop the `ClassDivision` table. If the table is not empty, all the data it contains will be lost.
  - A unique constraint covering the columns `[roll_number,institute_id,academicGroupId]` on the table `Student` will be added. If there are existing duplicate values, this will fail.
  - Added the required column `type` to the `Institute` table without a default value. This is not possible if the table is not empty.
  - Added the required column `academicGroupId` to the `Paper` table without a default value. This is not possible if the table is not empty.
  - Added the required column `academicGroupId` to the `Result` table without a default value. This is not possible if the table is not empty.
  - Added the required column `academicGroupId` to the `Student` table without a default value. This is not possible if the table is not empty.

*/
-- CreateEnum
CREATE TYPE "public"."InstituteType" AS ENUM ('SCHOOL', 'COLLEGE');

-- DropForeignKey
ALTER TABLE "public"."Class" DROP CONSTRAINT "Class_instituteId_fkey";

-- DropForeignKey
ALTER TABLE "public"."ClassDivision" DROP CONSTRAINT "ClassDivision_classId_fkey";

-- DropForeignKey
ALTER TABLE "public"."ClassDivision" DROP CONSTRAINT "ClassDivision_instituteId_fkey";

-- DropForeignKey
ALTER TABLE "public"."Paper" DROP CONSTRAINT "Paper_classDivisionId_fkey";

-- DropForeignKey
ALTER TABLE "public"."Result" DROP CONSTRAINT "Result_classDivisionId_fkey";

-- DropForeignKey
ALTER TABLE "public"."Student" DROP CONSTRAINT "Student_classDivisionId_fkey";

-- DropIndex
DROP INDEX "public"."Result_classDivisionId_idx";

-- DropIndex
DROP INDEX "public"."Student_institute_id_classDivisionId_idx";

-- DropIndex
DROP INDEX "public"."Student_roll_number_institute_id_classDivisionId_key";

-- AlterTable
ALTER TABLE "public"."Institute" ADD COLUMN     "type" "public"."InstituteType" NOT NULL;

-- AlterTable
ALTER TABLE "public"."Paper" DROP COLUMN "classDivisionId",
ADD COLUMN     "academicGroupId" TEXT NOT NULL;

-- AlterTable
ALTER TABLE "public"."Result" DROP COLUMN "classDivisionId",
ADD COLUMN     "academicGroupId" TEXT NOT NULL;

-- AlterTable
ALTER TABLE "public"."Student" DROP COLUMN "classDivisionId",
ADD COLUMN     "academicGroupId" TEXT NOT NULL;

-- DropTable
DROP TABLE "public"."Class";

-- DropTable
DROP TABLE "public"."ClassDivision";

-- CreateTable
CREATE TABLE "public"."AcademicGroup" (
    "id" TEXT NOT NULL,
    "class" INTEGER,
    "division" TEXT,
    "department" TEXT,
    "year" INTEGER,
    "section" TEXT,
    "label" TEXT NOT NULL,
    "instituteId" TEXT NOT NULL,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "AcademicGroup_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "AcademicGroup_instituteId_label_key" ON "public"."AcademicGroup"("instituteId", "label");

-- CreateIndex
CREATE INDEX "Result_academicGroupId_idx" ON "public"."Result"("academicGroupId");

-- CreateIndex
CREATE INDEX "Student_institute_id_academicGroupId_idx" ON "public"."Student"("institute_id", "academicGroupId");

-- CreateIndex
CREATE UNIQUE INDEX "Student_roll_number_institute_id_academicGroupId_key" ON "public"."Student"("roll_number", "institute_id", "academicGroupId");

-- AddForeignKey
ALTER TABLE "public"."Student" ADD CONSTRAINT "Student_academicGroupId_fkey" FOREIGN KEY ("academicGroupId") REFERENCES "public"."AcademicGroup"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "public"."Result" ADD CONSTRAINT "Result_academicGroupId_fkey" FOREIGN KEY ("academicGroupId") REFERENCES "public"."AcademicGroup"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "public"."Paper" ADD CONSTRAINT "Paper_academicGroupId_fkey" FOREIGN KEY ("academicGroupId") REFERENCES "public"."AcademicGroup"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "public"."AcademicGroup" ADD CONSTRAINT "AcademicGroup_instituteId_fkey" FOREIGN KEY ("instituteId") REFERENCES "public"."Institute"("id") ON DELETE CASCADE ON UPDATE CASCADE;
