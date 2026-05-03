/*
  Warnings:

  - Made the column `renavam` on table `vehicles` required. This step will fail if there are existing NULL values in that column.
  - Made the column `chassis` on table `vehicles` required. This step will fail if there are existing NULL values in that column.
  - Made the column `year` on table `vehicles` required. This step will fail if there are existing NULL values in that column.
  - Made the column `color` on table `vehicles` required. This step will fail if there are existing NULL values in that column.

*/
-- AlterTable
ALTER TABLE "core"."vehicles" ALTER COLUMN "renavam" SET NOT NULL,
ALTER COLUMN "chassis" SET NOT NULL,
ALTER COLUMN "year" SET NOT NULL,
ALTER COLUMN "color" SET NOT NULL;
