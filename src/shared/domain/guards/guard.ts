import { DomainException } from '../exceptions/domain.exception';

export class Guard {
  static empty(value: string | null | undefined, field: string): void {
    if (!value?.trim()) {
      throw new DomainException(`${field} is required`);
    }
  }

  static nullOrUndefined<T>(value: T | null | undefined, field: string): void {
    if (value === null || value === undefined) {
      throw new DomainException(`${field} is required`);
    }
  }

  static invalidNumber(value: number | null | undefined, field: string): void {
    if (value === null || value === undefined || value <= 0) {
      throw new DomainException(`${field} is required`);
    }
  }
}
