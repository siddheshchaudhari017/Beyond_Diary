import { DatabaseError } from 'pg';
import { AppError } from './app-error.js';
import { describeError } from './describe-error.js';

describe('describeError', () => {
  it('leaves out messages, including lines that look like stack frames', () => {
    const text = describeError(
      new TypeError('my secret day\n    at grandma house (kitchen:1:1)'),
    );
    expect(text).toMatch(/^TypeError\n\s+at .*describe-error\.spec/);
    expect(text).not.toMatch(/secret|grandma/);
  });

  it('describes causes without their messages', () => {
    const text = describeError(
      new Error('outer secret', { cause: new RangeError('inner secret') }),
    );
    expect(text).toMatch(/caused by RangeError/);
    expect(text).not.toMatch(/secret/);
  });

  it('keeps the parts of a database error that identify the rule', () => {
    const error = new DatabaseError('secret', 6, 'error');
    Object.assign(error, {
      code: '23514',
      table: 'entries',
      constraint: 'entries_check',
      detail: 'Failing row contains (secret)',
    });
    expect(describeError(error)).toMatch(/23514 entries entries_check/);
    expect(describeError(error)).not.toMatch(/secret/);
  });

  it('handles known errors and thrown values that are not errors', () => {
    expect(describeError(new AppError('CONFLICT', 'x'))).toBe('CONFLICT');
    expect(describeError('secret')).toBe('string');
    expect(
      describeError({
        message: 'secret',
        stack: 'Error: secret\n    at a:1:1',
      }),
    ).toBe('Error\n    at a:1:1');
  });
});
