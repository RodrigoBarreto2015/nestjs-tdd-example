import { Module } from '@nestjs/common';
import { VehicleController } from './interface/dto/vehicle.controller';
import { CreateVehicleUseCase } from './application/use-cases/create/create-vehicle.use-case';
import { PrismaVehicleRepository } from './infra/repositories/prisma-vehicle.repository';
import { VEHICLE_REPOSITORY } from './application/repositories/vehicle.repository';

@Module({
  controllers: [VehicleController],
  providers: [
    CreateVehicleUseCase,
    {
      provide: VEHICLE_REPOSITORY,
      useClass: PrismaVehicleRepository,
    },
  ],
})
export class VehicleModule {}
