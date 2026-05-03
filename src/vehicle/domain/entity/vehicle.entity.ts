import { Guard } from '@shared/domain/guards/guard';
import { VehicleStatus } from '../enums/vehicle-status.enum';
import { Slug } from '../value-objects/slug.vo';
import { Plate } from '../value-objects/plate.vo';
import { Renavam } from '../value-objects/renavam.vo';
import { Chassi } from '../value-objects/chassi.vo';

type VehicleProps = {
  id?: string;
  slug: string;
  plate: string;
  renavam: string;
  chassi: string;
  brand: string;
  model: string;
  year: number;
  color: string;
  status: VehicleStatus;
  createdAt?: Date;
  updatedAt?: Date;
};

export type CreateVehicleProps = Omit<
  VehicleProps,
  'id' | 'slug' | 'status' | 'createdAt' | 'updatedAt'
>;

export class Vehicle {
  private constructor(private readonly props: VehicleProps) {}

  static create(props: CreateVehicleProps): Vehicle {
    Guard.empty(props.plate, 'Vehicle plate');
    Guard.empty(props.brand, 'Vehicle brand');
    Guard.empty(props.model, 'Vehicle model');
    Guard.empty(props.renavam, 'Vehicle renavam');
    Guard.empty(props.chassi, 'Vehicle chassi');
    Guard.invalidNumber(props.year, 'Vehicle year');
    Guard.empty(props.color, 'Vehicle color');

    const plate = Plate.create(props.plate).value;
    const slug = Slug.create(props.model, plate).value;
    const renavam = Renavam.create(props.renavam).value;
    const chassi = Chassi.create(props.chassi).value;

    return new Vehicle({
      ...props,
      slug,
      plate,
      renavam,
      chassi: chassi,
      status: VehicleStatus.AVAILABLE,
      createdAt: new Date(),
      updatedAt: new Date(),
    });
  }

  static restore(props: VehicleProps): Vehicle {
    return new Vehicle(props);
  }

  get id() {
    return this.props.id;
  }
  get slug() {
    return this.props.slug;
  }
  get plate() {
    return this.props.plate;
  }
  get renavam() {
    return this.props.renavam;
  }
  get chassi() {
    return this.props.chassi;
  }
  get brand() {
    return this.props.brand;
  }
  get model() {
    return this.props.model;
  }
  get year() {
    return this.props.year;
  }
  get color() {
    return this.props.color;
  }
  get status() {
    return this.props.status;
  }
  get createdAt() {
    return this.props.createdAt;
  }
  get updatedAt() {
    return this.props.updatedAt;
  }
}
