import { describe, it, expect } from 'bun:test';

function validateTool(command: string) {
  return { allowed: command.startsWith('safe') };
}

describe('validateTool', () => {
  describe('Command validation', () => {
    it('allows safe commands', () => {
      const result = validateTool('safe echo hello');
      expect(result).toMatchSnapshot();
    });

    it('blocks unsafe commands', () => {
      const result = validateTool('rm -rf /');
      expect(result).toMatchSnapshot();
    });

    it('handles empty input', () => {
      const result = validateTool('');
      expect(result).toMatchSnapshot();
    });
  });

  describe('Edge cases', () => {
    it('handles special characters', () => {
      const result = validateTool('safe command with spaces');
      expect(result).toMatchSnapshot();
    });

    it('handles long commands', () => {
      const result = validateTool('unsafe but very long command that goes on and on');
      expect(result).toMatchSnapshot();
    });
  });
});
