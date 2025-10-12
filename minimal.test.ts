import { describe, it, expect } from 'bun:test';

describe('Minimal repro', () => {
  it('simple snapshot test', () => {
    const result = { value: 42 };
    expect(result).toMatchSnapshot();
  });
});
