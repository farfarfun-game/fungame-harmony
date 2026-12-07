import nativeCore from 'libfungame_napi.so';

interface NativeEnvelope<T> {
  ok?: T;
  err?: string;
}

function unwrap<T>(raw: string): T {
  const parsed = JSON.parse(raw) as NativeEnvelope<T>;
  if (parsed.err !== undefined) {
    throw new Error(parsed.err);
  }
  return parsed.ok as T;
}

export class RustCoreBridge {
  static supportedGameIds(): number[] {
    return unwrap<number[]>(nativeCore.supportedGames());
  }

  static createSession(gameId: number, levelJson: Record<string, Object>): { handle: number; snapshot: Record<string, Object> } {
    return unwrap(nativeCore.sessionCreate(gameId, JSON.stringify(levelJson)));
  }

  static dispatch(handle: number, action: Record<string, Object>): { outcome: Record<string, Object>; snapshot: Record<string, Object> } {
    return unwrap(nativeCore.sessionDispatch(handle, JSON.stringify(action)));
  }

  static snapshot(handle: number): Record<string, Object> {
    return unwrap(nativeCore.sessionSnapshot(handle));
  }

  static finalize(handle: number, reason: string, forceFail = false, timedOut = false): Record<string, Object> {
    return unwrap(nativeCore.sessionFinalize(handle, JSON.stringify({ reason, forceFail, timedOut })));
  }

  static destroy(handle: number): void {
    nativeCore.sessionDestroy(handle);
  }
}
