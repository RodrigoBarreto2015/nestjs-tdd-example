import { VehicleStatus } from '@vehicle/domain/enums/vehicle-status.enum';

export const VEHICLE_REPOSITORY = Symbol('VEHICLE_REPOSITORY');

export type CreateVehicleInput = {
  slug: string;
  plate: string;
  brand: string;
  model: string;
  renavam: string;
  chassi: string;
  year: number;
  color: string;
  status: VehicleStatus;
};

export type VehicleOutput = {
  id: string;
  slug: string;
  plate: string;
  brand: string;
  model: string;
  renavam: string;
  chassi: string;
  year: number;
  color: string;
  status: VehicleStatus;
  createdAt: Date;
  updatedAt: Date;
};

export interface IVehicleRepository {
  findByPlate(plate: string): Promise<VehicleOutput | null>;
  findBySlug(slug: string): Promise<VehicleOutput | null>;
  findByRenavam(renavam: string): Promise<VehicleOutput | null>;
  findByChassi(chassi: string): Promise<VehicleOutput | null>;
  create(data: CreateVehicleInput): Promise<VehicleOutput>;
}
