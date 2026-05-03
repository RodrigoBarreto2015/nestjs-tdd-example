import { Slug } from './slug.vo';

describe('Slug VO', () => {
  it('should create a valid slug', () => {
    const slug = Slug.create('fazer 250', 'ABC1234');
    expect(slug.value).toBe('fazer-250-abc1234');
  });
});
