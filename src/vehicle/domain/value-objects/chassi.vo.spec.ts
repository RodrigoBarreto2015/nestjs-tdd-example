import { InvalidChassiException } from '../exceptions/invalid-chassi.exception';
import { Chassi } from './chassi.vo';

describe('Chassi VO', () => {
  it('should create a valid chassi', () => {
    const validChassi = Chassi.create('9BWZZZ377VT004251');
    expect(validChassi.value).toBe('9BWZZZ377VT004251');
  });

  it('should fail to create an invalid chassi', () => {
    expect(() => Chassi.create('INVALIDCHASSI')).toThrow(
      InvalidChassiException,
    );
  });
});
