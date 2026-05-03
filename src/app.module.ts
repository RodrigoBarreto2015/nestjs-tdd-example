import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { PrismaModule } from '@shared/infra/prisma/prisma.module';
import { VehicleModule } from '@vehicle/vehicle.module';

@Module({
  imports: [
    ConfigModule.forRoot({ isGlobal: true }),
    VehicleModule,
    PrismaModule,
  ],
})
export class AppModule {}
