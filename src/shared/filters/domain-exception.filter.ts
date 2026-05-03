import {
  ArgumentsHost,
  Catch,
  ExceptionFilter,
  HttpStatus,
} from '@nestjs/common';
import { DomainException } from '@shared/domain/exceptions/domain.exception';
import { Response } from 'express';

const CONFLICT_CODES = new Set(['VEHICLE_ALREADY_EXISTS']);

@Catch(DomainException)
export class DomainExceptionFilter implements ExceptionFilter {
  catch(exception: DomainException, host: ArgumentsHost) {
    const ctx = host.switchToHttp();
    const response = ctx.getResponse<Response>();

    const statusCode = CONFLICT_CODES.has(exception.code)
      ? HttpStatus.CONFLICT
      : HttpStatus.UNPROCESSABLE_ENTITY;

    response.status(statusCode).json({
      statusCode,
      error: exception.code,
      message: exception.message,
    });
  }
}
