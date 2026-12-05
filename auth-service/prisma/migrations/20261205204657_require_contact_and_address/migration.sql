/*
  Warnings:

  - Made the column `address` on table `users` required. This step will fail if there are existing NULL values in that column.
  - Made the column `contact_number` on table `users` required. This step will fail if there are existing NULL values in that column.

*/
-- AlterTable
ALTER TABLE "users" ALTER COLUMN "address" SET NOT NULL,
ALTER COLUMN "contact_number" SET NOT NULL;
