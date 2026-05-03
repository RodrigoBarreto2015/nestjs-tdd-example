import { Guard } from '@shared/domain/guards/guard';
import { InvalidRenavamException } from '../exceptions/invalid-renavam.exception';

export class Renavam {
  private constructor(private readonly _value: string) {}

  static create(value: string): Renavam {
    Guard.nullOrUndefined(value, 'Renavam is required');

    if (value.length !== 11) {
      throw new InvalidRenavamException('Invalid Renavam');
    }

    return new Renavam(value);
  }

  get value(): string {
    return this._value;
  }
}
