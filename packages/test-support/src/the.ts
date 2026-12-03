import { Harness } from './harness.ts'

/** Holds the values that `the()` asserts on. It drives no component. */
class Value extends Harness {
  of<T>(read: T | (() => T)): Promise<T> {
    return Promise.resolve(typeof read === 'function' ? (read as () => T)() : read)
  }
}

let value: Value | undefined

/**
 * A value as a promise with a `should`, for state a test keeps itself (a form it submitted, a
 * callback it recorded). Give it a function to read the value again on each attempt.
 *
 *   await the(submitted).should.eql([['name', 'Ada']])
 */
export function the<T>(read: T | (() => T)): Promise<T> {
  value ??= new Value()
  return value.of(read)
}
