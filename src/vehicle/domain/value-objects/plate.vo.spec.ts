import { InvalidPlateFormatException } from '../exceptions/invalid-plate-format.exception';
import { Plate } from './plate.vo';

describe('Plate VO', () => {
  it('should create a valid plate', () => {
    const plate = Plate.create('ABC1D23');
    expect(plate.value).toBe('ABC1D23');
  });

  it('should create only valid license plates using regex', () => {
    const validPlates = ['ABC1D23', 'XYZ9Z99', 'AAA0A00'];
    validPlates.forEach((plate) => {
      expect(Plate.create(plate).value).toBe(plate);
    });
  });

  it('should throw an error for invalid plate formats', () => {
    expect(() => Plate.create('XYZ9Z999')).toThrow(InvalidPlateFormatException);
  });
});
