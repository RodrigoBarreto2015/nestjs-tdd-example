/// <reference types="jest" />

import { DomainException } from '@shared/domain/exceptions/domain.exception';
import { VehicleStatus } from '../enums/vehicle-status.enum';
import { Vehicle } from './vehicle.entity';

describe('Vehicle', () => {
  describe('create', () => {
    it('should create a new vehicle with AVAILABLE status', () => {
      const vehicle = Vehicle.create({
        plate: 'ABC1D23',
        brand: 'Yamaha',
        model: 'Fazer 250',
        renavam: '12345678901',
        chassi: '9C2KCZB1X7R123456',
        year: 2020,
        color: 'Preta',
      });

      expect(vehicle.slug).toBe('fazer-250-abc1d23');
      expect(vehicle.plate).toBe('ABC1D23');
      expect(vehicle.brand).toBe('Yamaha');
      expect(vehicle.model).toBe('Fazer 250');
      expect(vehicle.renavam).toBe('12345678901');
      expect(vehicle.chassi).toBe('9C2KCZB1X7R123456');
      expect(vehicle.year).toBe(2020);
      expect(vehicle.color).toBe('Preta');
      expect(vehicle.status).toBe(VehicleStatus.AVAILABLE);
    });

    const makeProps = (overrides = {}) => ({
      plate: 'ABC1D23',
      brand: 'Yamaha',
      model: 'Fazer 250',
      renavam: '123456789012',
      chassi: '9C2KCZB1X7R123456',
      year: 2020,
      color: 'Preta',
      ...overrides,
    });

    it('should throw if plate is missing', () => {
      const action = () => Vehicle.create(makeProps({ plate: '' }));

      expect(action).toThrow(DomainException);
    });

    it('should throw if brand is missing', () => {
      const action = () => Vehicle.create(makeProps({ brand: '' }));

      expect(action).toThrow(DomainException);
    });

    it('should throw if model is missing', () => {
      const action = () => Vehicle.create(makeProps({ model: '' }));

      expect(action).toThrow(DomainException);
    });

    it('should throw if renavam is missing', () => {
      const action = () => Vehicle.create(makeProps({ renavam: '' }));

      expect(action).toThrow(DomainException);
    });

    it('should throw if chassi is missing', () => {
      const action = () => Vehicle.create(makeProps({ chassi: '' }));

      expect(action).toThrow(DomainException);
    });

    it('should throw if year is invalid', () => {
      const action = () => Vehicle.create(makeProps({ year: 0 }));

      expect(action).toThrow(DomainException);
    });

    it('should throw if color is missing', () => {
      const action = () => Vehicle.create(makeProps({ color: '' }));

      expect(action).toThrow(DomainException);
    });
  });
});
