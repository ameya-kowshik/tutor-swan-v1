/*
  Warnings:

  - The values [Pending,Active,Inactive,Blocked] on the enum `UserStatus` will be removed. If these variants are still used in the database, this will fail.
  - You are about to drop the column `class` on the `AcademicGroup` table. All the data in the column will be lost.
  - You are about to drop the column `division` on the `AcademicGroup` table. All the data in the column will be lost.
  - You are about to drop the column `is_activated` on the `Admin` table. All the data in the column will be lost.

*/
-- CreateEnum
CREATE TYPE "public"."adminStatus" AS ENUM ('PENDING_OTP', 'PENDING_PAYMENT', 'ACTIVE');

-- AlterEnum
BEGIN;
CREATE TYPE "public"."UserStatus_new" AS ENUM ('PENDING_OTP', 'PENDING_APPROVAL', 'ACTIVE', 'BLOCKED');
ALTER TABLE "public"."Student" ALTER COLUMN "status" DROP DEFAULT;
ALTER TABLE "public"."Teacher" ALTER COLUMN "status" DROP DEFAULT;
ALTER TABLE "public"."Teacher" ALTER COLUMN "status" TYPE "public"."UserStatus_new" USING ("status"::text::"public"."UserStatus_new");
ALTER TABLE "public"."Student" ALTER COLUMN "status" TYPE "public"."UserStatus_new" USING ("status"::text::"public"."UserStatus_new");
ALTER TYPE "public"."UserStatus" RENAME TO "UserStatus_old";
ALTER TYPE "public"."UserStatus_new" RENAME TO "UserStatus";
DROP TYPE "public"."UserStatus_old";
ALTER TABLE "public"."Student" ALTER COLUMN "status" SET DEFAULT 'PENDING_OTP';
ALTER TABLE "public"."Teacher" ALTER COLUMN "status" SET DEFAULT 'PENDING_OTP';
COMMIT;

-- AlterTable
ALTER TABLE "public"."AcademicGroup" DROP COLUMN "class",
DROP COLUMN "division";

-- AlterTable
ALTER TABLE "public"."Admin" DROP COLUMN "is_activated",
ADD COLUMN     "emailVerified" BOOLEAN NOT NULL DEFAULT false,
ADD COLUMN     "status" "public"."adminStatus" NOT NULL DEFAULT 'PENDING_OTP';

-- AlterTable
ALTER TABLE "public"."Student" ALTER COLUMN "status" SET DEFAULT 'PENDING_OTP';

-- AlterTable
ALTER TABLE "public"."Teacher" ADD COLUMN     "emailVerified" BOOLEAN NOT NULL DEFAULT false,
ALTER COLUMN "status" SET DEFAULT 'PENDING_OTP';
