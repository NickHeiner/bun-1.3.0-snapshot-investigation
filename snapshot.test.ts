import { describe, it, expect } from 'bun:test';

describe('Snapshot test', () => {
  it('should match snapshot', () => {
    const result = { foo: 'bar', num: 42 };
    expect(result).toMatchSnapshot();
  });

  it('should match another snapshot', () => {
    const result = { hello: 'world' };
    expect(result).toMatchSnapshot();
  });
});
