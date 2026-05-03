import { Inject, Injectable } from '@nestjs/common';
import {
  CreateVehicleInput,
  IVehicleRepository,
  VEHICLE_REPOSITORY,
} from '@vehicle/application/repositories/vehicle.repository';
import { Vehicle } from '@vehicle/domain/entity/vehicle.entity';
import { VehicleAlreadyExistsException } from '@vehicle/domain/exceptions/vehicle-already-exists.exception';

type CreateVehicleUseCaseInput = Omit<CreateVehicleInput, 'status' | 'slug'>;

@Injectable()
export class CreateVehicleUseCase {
  constructor(
    @Inject(VEHICLE_REPOSITORY)
    private readonly vehicleRepository: IVehicleRepository,
  ) {}

  async execute(input: CreateVehicleUseCaseInput) {
    const vehicle = Vehicle.create(input);

    const existisByPlate = await this.vehicleRepository.findByPlate(
      vehicle.plate,
    );

    if (existisByPlate) {
      throw new VehicleAlreadyExistsException('plate', vehicle.plate);
    }

    const existisBySlug = await this.vehicleRepository.findBySlug(vehicle.slug);

    if (existisBySlug) {
      throw new VehicleAlreadyExistsException('slug', vehicle.slug);
    }

    const existisByRenavam = await this.vehicleRepository.findByRenavam(
      vehicle.renavam,
    );

    if (existisByRenavam) {
      throw new VehicleAlreadyExistsException('renavam', vehicle.renavam);
    }

    const existisByChassi = await this.vehicleRepository.findByChassi(
      vehicle.chassi,
    );

    if (existisByChassi) {
      throw new VehicleAlreadyExistsException('chassi', vehicle.chassi);
    }

    return this.vehicleRepository.create({
      plate: vehicle.plate,
      brand: vehicle.brand,
      model: vehicle.model,
      renavam: vehicle.renavam,
      chassi: vehicle.chassi,
      year: vehicle.year,
      color: vehicle.color,
      status: vehicle.status,
      slug: vehicle.slug,
    });
  }
}
