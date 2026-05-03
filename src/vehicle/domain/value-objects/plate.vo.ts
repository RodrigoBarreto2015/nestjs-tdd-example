import { Guard } from '@shared/domain/guards/guard';
import { InvalidPlateFormatException } from '../exceptions/invalid-plate-format.exception';

export class Plate {
  private constructor(private readonly _value: string) {}

  static create(plate: string): Plate {
    if (!plate || !plate.trim()) {
      Guard.empty(plate, 'Vehicle plate');
    }

    const normalizedPlate = plate.trim().replace('-', '').toUpperCase();

    const plateRegex = /^[A-Z]{3}[0-9][A-Z0-9][0-9]{2}$/;

    if (!plateRegex.test(normalizedPlate)) {
      throw new InvalidPlateFormatException('Invalid plate format!');
    }

    return new Plate(normalizedPlate);
  }

  get value() {
    return this._value;
  }
}
