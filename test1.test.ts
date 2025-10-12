import { describe, it, expect } from 'bun:test';

describe('Test 1', () => {
  it('snapshot 1', () => {
    expect({ value: 1 }).toMatchSnapshot();
  });
  it('snapshot 2', () => {
    expect({ value: 2 }).toMatchSnapshot();
  });
});
