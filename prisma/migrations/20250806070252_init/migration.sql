/*
  Warnings:

  - A unique constraint covering the columns `[admin_id]` on the table `Institute` will be added. If there are existing duplicate values, this will fail.
  - Added the required column `admin_id` to the `Institute` table without a default value. This is not possible if the table is not empty.

*/
-- DropForeignKey
ALTER TABLE "public"."Admin" DROP CONSTRAINT "Admin_institute_id_fkey";

-- AlterTable
ALTER TABLE "public"."Institute" ADD COLUMN     "admin_id" TEXT NOT NULL;

-- CreateIndex
CREATE UNIQUE INDEX "Institute_admin_id_key" ON "public"."Institute"("admin_id");

-- AddForeignKey
ALTER TABLE "public"."Institute" ADD CONSTRAINT "Institute_admin_id_fkey" FOREIGN KEY ("admin_id") REFERENCES "public"."Admin"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
