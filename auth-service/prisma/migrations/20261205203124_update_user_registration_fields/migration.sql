/*
  Warnings:

  - You are about to drop the column `role` on the `users` table. All the data in the column will be lost.
  - You are about to drop the column `status` on the `users` table. All the data in the column will be lost.

*/
-- DropIndex
DROP INDEX "users_status_idx";

-- AlterTable
ALTER TABLE "users" DROP COLUMN "role",
DROP COLUMN "status",
ADD COLUMN     "address" VARCHAR(500),
ADD COLUMN     "contact_number" VARCHAR(20);

-- DropEnum
DROP TYPE "UserRole";

-- DropEnum
DROP TYPE "UserStatus";
