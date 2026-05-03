import { DomainException } from '@shared/domain/exceptions/domain.exception';

export class InvalidRenavamException extends DomainException {
  constructor(message: string) {
    super(message);
    this.name = 'InvalidRenavamException';
  }
}
