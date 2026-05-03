/*
  Warnings:

  - A unique constraint covering the columns `[renavam]` on the table `vehicles` will be added. If there are existing duplicate values, this will fail.
  - A unique constraint covering the columns `[chassi]` on the table `vehicles` will be added. If there are existing duplicate values, this will fail.

*/
-- CreateIndex
CREATE UNIQUE INDEX "vehicles_renavam_key" ON "core"."vehicles"("renavam");

-- CreateIndex
CREATE UNIQUE INDEX "vehicles_chassi_key" ON "core"."vehicles"("chassi");
