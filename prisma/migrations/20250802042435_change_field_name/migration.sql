/*
  Warnings:

  - You are about to drop the column `attemps` on the `OtpToken` table. All the data in the column will be lost.

*/
-- AlterTable
ALTER TABLE "public"."OtpToken" DROP COLUMN "attemps",
ADD COLUMN     "attempts" INTEGER NOT NULL DEFAULT 0;
