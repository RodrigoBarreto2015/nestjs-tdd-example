import { Guard } from '@shared/domain/guards/guard';

export class Slug {
  private constructor(private readonly _value: string) {}

  static create(model: string, plate: string): Slug {
    Guard.empty(model, 'Vehicle model');
    Guard.empty(plate, 'Vehicle plate');

    const normalizedModel = model.trim().toLowerCase();
    const normalizedPlate = plate.trim().toLowerCase();

    const slugValue = `${normalizedModel}-${normalizedPlate}`
      .normalize('NFD')
      .replace(/[\u0300-\u036f]/g, '')
      .replace(/[^a-z0-9]+/g, '-')
      .replace(/^-|-$/g, '')
      .replace(' ', '-');

    return new Slug(slugValue);
  }

  get value() {
    return this._value;
  }
}
