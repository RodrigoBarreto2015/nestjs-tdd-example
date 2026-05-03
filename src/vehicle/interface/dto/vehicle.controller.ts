import { Body, Controller, HttpCode, HttpStatus, Post } from '@nestjs/common';
import { CreateVehicleUseCase } from '@vehicle/application/use-cases/create/create-vehicle.use-case';
import { CreateVehicleDto } from './create-vehicle.dto';

@Controller('vehicles')
export class VehicleController {
  constructor(private readonly createVehicleUseCase: CreateVehicleUseCase) {}

  @Post()
  @HttpCode(HttpStatus.CREATED)
  create(@Body() dto: CreateVehicleDto) {
    return this.createVehicleUseCase.execute(dto);
  }
}
