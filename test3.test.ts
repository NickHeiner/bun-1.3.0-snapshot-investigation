import { describe, it, expect } from 'bun:test';

describe('Test 3', () => {
  it('snapshot 1', () => {
    expect({ value: 'x' }).toMatchSnapshot();
  });
  it('snapshot 2', () => {
    expect({ value: 'y' }).toMatchSnapshot();
  });
});
