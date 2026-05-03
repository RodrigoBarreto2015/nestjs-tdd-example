import { Guard } from '@shared/domain/guards/guard';
import { InvalidChassiException } from '../exceptions/invalid-chassi.exception';

export class Chassi {
  private constructor(private readonly _value: string) {}

  static create(chassi: string): Chassi {
    Guard.empty(chassi, 'Chassi is required');

    if (chassi.length !== 17) {
      throw new InvalidChassiException(
        'Chassi must be exactly 17 characters long',
      );
    }

    return new Chassi(chassi);
  }

  get value(): string {
    return this._value;
  }
}
