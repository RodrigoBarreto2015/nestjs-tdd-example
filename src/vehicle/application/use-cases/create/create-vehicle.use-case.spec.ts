import { Test, TestingModule } from '@nestjs/testing';
import {
  VEHICLE_RREPOSITORY,
  VehicleOutput,
} from '@vehicle/application/repositories/vehicle.repository';
import { VehicleStatus } from '@vehicle/domain/enums/vehicle-status.enum';
import { CreateVehicleUseCase } from './create-vehicle.use-case';

const fakeOutput = (overrides?: Partial<VehicleOutput>): VehicleOutput => ({
  id: 'uuid-123',
  slug: 'fazer-250-abc1d23',
  plate: 'ABC1D24',
  brand: 'Yamaha',
  renavam: '12345678900',
  chassi: '9C2KCZB1X7R123456',
  year: 2020,
  color: 'Red',
  model: 'Fazer 250',
  status: VehicleStatus.AVAILABLE,
  createdAt: new Date(),
  updatedAt: new Date(),
  ...overrides,
});

describe('CreateVehicleUseCase', () => {
  let useCase: CreateVehicleUseCase;

  const mockVehicleRepository = {
    findByPlate: jest.fn(),
    findBySlug: jest.fn(),
    create: jest.fn(),
  };

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        CreateVehicleUseCase,
        { provide: VEHICLE_RREPOSITORY, useValue: mockVehicleRepository },
      ],
    }).compile();

    useCase = module.get(CreateVehicleUseCase);
    jest.clearAllMocks();
  });

  it('deve criar um veículo com status AVAILABLE', async () => {
    mockVehicleRepository.findByPlate.mockResolvedValue(null);
    mockVehicleRepository.findBySlug.mockResolvedValue(null);
    mockVehicleRepository.create.mockResolvedValue(fakeOutput());

    const result = await useCase.execute({
      slug: 'fazer-250-abc1d23',
      plate: 'ABC1D23',
      brand: 'Yamaha',
      model: 'Fazer 250',
      renavam: '12345678900',
      chassi: '9C2KCZB1X7R123456',
      year: 2020,
      color: 'Red',
    });

    expect(result.status).toBe('AVAILABLE');
    expect(mockVehicleRepository.findByPlate).toHaveBeenCalledWith('ABC1D23');
    expect(mockVehicleRepository.findBySlug).toHaveBeenCalledWith(
      'fazer-250-abc1d23',
    );
    expect(mockVehicleRepository.create).toHaveBeenCalledWith({
      slug: 'fazer-250-abc1d23',
      plate: 'ABC1D23',
      brand: 'Yamaha',
      model: 'Fazer 250',
      renavam: '12345678900',
      chassi: '9C2KCZB1X7R123456',
      year: 2020,
      color: 'Red',
      status: 'AVAILABLE',
    });
  });

  it('should throw VehicleAlreadyExistsException if plate already exists', async () => {
    mockVehicleRepository.findByPlate.mockResolvedValue(fakeOutput());

    await expect(
      useCase.execute({
        slug: 'fazer-250-abc1d23',
        plate: 'ABC1D23',
        brand: 'Yamaha',
        model: 'Fazer 250',
        renavam: '12345678900',
        chassi: '9C2KCZB1X7R123456',
        year: 2020,
        color: 'Red',
      }),
    ).rejects.toThrow('Vehicle with plate ABC1D23 already exists');

    expect(mockVehicleRepository.create).not.toHaveBeenCalled();
  });
});
