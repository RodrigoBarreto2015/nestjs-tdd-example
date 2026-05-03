import { Injectable } from '@nestjs/common';
import { PrismaService } from '@shared/infra/prisma/prisma.service';
import {
  CreateVehicleInput,
  IVehicleRepository,
  VehicleOutput,
} from '@vehicle/application/repositories/vehicle.repository';
import { VehicleStatus } from '@vehicle/domain/enums/vehicle-status.enum';

@Injectable()
export class PrismaVehicleRepository implements IVehicleRepository {
  constructor(private readonly prisma: PrismaService) {}

  async findByPlate(plate: string): Promise<VehicleOutput | null> {
    const row = await this.prisma.vehicles.findUnique({
      where: { plate },
    });
    return row ? this.toOutput(row) : null;
  }
  async findBySlug(slug: string): Promise<VehicleOutput | null> {
    const row = await this.prisma.vehicles.findUnique({
      where: { slug },
    });
    return row ? this.toOutput(row) : null;
  }

  async findByRenavam(renavam: string): Promise<VehicleOutput | null> {
    const row = await this.prisma.vehicles.findUnique({
      where: { renavam },
    });
    return row ? this.toOutput(row) : null;
  }
  async findByChassi(chassi: string): Promise<VehicleOutput | null> {
    const row = await this.prisma.vehicles.findUnique({
      where: { chassi },
    });
    return row ? this.toOutput(row) : null;
  }
  async create(data: CreateVehicleInput): Promise<VehicleOutput> {
    const row = await this.prisma.vehicles.create({
      data: {
        slug: data.slug,
        plate: data.plate,
        brand: data.brand,
        model: data.model,
        renavam: data.renavam ?? null,
        chassi: data.chassi ?? null,
        year: data.year ?? null,
        color: data.color ?? null,
        status: data.status,
      },
    });
    return this.toOutput(row);
  }
  private toOutput(row: {
    id: string;
    slug: string;
    plate: string;
    brand: string;
    model: string;
    renavam: string;
    chassi: string;
    year: number;
    color: string;
    status: string;
    created_at: Date;
    updated_at: Date;
  }): VehicleOutput {
    return {
      id: row.id,
      slug: row.slug,
      plate: row.plate,
      brand: row.brand,
      model: row.model,
      renavam: row.renavam,
      chassi: row.chassi,
      year: row.year,
      color: row.color,
      status: row.status as VehicleStatus,
      createdAt: row.created_at,
      updatedAt: row.updated_at,
    };
  }
}
