/*
  Warnings:

  - A unique constraint covering the columns `[roll_number,institute_id,classDivisionId]` on the table `Student` will be added. If there are existing duplicate values, this will fail.

*/
-- DropIndex
DROP INDEX "public"."Student_roll_number_institute_id_key";

-- AlterTable
ALTER TABLE "public"."Student" ALTER COLUMN "roll_number" SET DATA TYPE TEXT;

-- CreateIndex
CREATE UNIQUE INDEX "Student_roll_number_institute_id_classDivisionId_key" ON "public"."Student"("roll_number", "institute_id", "classDivisionId");
