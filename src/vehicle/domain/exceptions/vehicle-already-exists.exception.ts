import { DomainException } from '@shared/domain/exceptions/domain.exception';

export class VehicleAlreadyExistsException extends DomainException {
  constructor(field: 'plate' | 'slug' | 'renavam' | 'chassi', value: string) {
    super(`Vehicle with ${field} ${value} already exists`);
    this.name = 'VehicleAlreadyExistsException';
  }
}
