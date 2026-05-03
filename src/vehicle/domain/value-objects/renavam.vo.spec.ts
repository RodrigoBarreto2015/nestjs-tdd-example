import { InvalidRenavamException } from '../exceptions/invalid-renavam.exception';
import { Renavam } from './renavam.vo';

describe('Renavam VO', () => {
  it('should create a valid Renavam', () => {
    const renavam = Renavam.create('12345678901');
    expect(renavam.value).toBe('12345678901');
  });

  it('should throw an error for invalid Renavam', () => {
    expect(() => Renavam.create('123456789012')).toThrow(
      InvalidRenavamException,
    );
  });
});
