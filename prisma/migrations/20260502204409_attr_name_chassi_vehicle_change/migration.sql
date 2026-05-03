/*
  Warnings:

  - You are about to drop the column `chassis` on the `vehicles` table. All the data in the column will be lost.
  - Added the required column `chassi` to the `vehicles` table without a default value. This is not possible if the table is not empty.

*/
-- AlterTable
ALTER TABLE "core"."vehicles" DROP COLUMN "chassis",
ADD COLUMN     "chassi" VARCHAR(50) NOT NULL;
