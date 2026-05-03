import { DomainException } from '@shared/domain/exceptions/domain.exception';

export class InvalidChassiException extends DomainException {
  constructor(message: string) {
    super(message);
    this.name = 'InvalidChassiException';
  }
}
