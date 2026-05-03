import {
  ArgumentsHost,
  Catch,
  ExceptionFilter,
  HttpException,
} from '@nestjs/common';
import { Response } from 'express';

@Catch(HttpException)
export class HttpExceptionFilter implements ExceptionFilter {
  catch(exception: HttpException, host: ArgumentsHost) {
    const ctx = host.switchToHttp();
    const response = ctx.getResponse<Response>();
    const statusCode = exception.getStatus();
    const body = exception.getResponse();

    const isObject = typeof body === 'object' && body !== null;

    const message = isObject ? (body as Record<string, unknown>).message : body;

    const error = isObject
      ? ((body as Record<string, unknown>).error ?? exception.name)
      : exception.name;

    response.status(statusCode).json({
      statusCode,
      error,
      message,
    });
  }
}
