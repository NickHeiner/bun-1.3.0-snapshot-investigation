import { describe, it, expect } from 'bun:test';

describe('Test 2', () => {
  it('snapshot 1', () => {
    expect({ value: 'a' }).toMatchSnapshot();
  });
  it('snapshot 2', () => {
    expect({ value: 'b' }).toMatchSnapshot();
  });
});
