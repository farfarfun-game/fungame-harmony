export const DEFAULT_SERVER_ADDRESS = 'https://fungame.farfarfun.com';

export interface ParsedServerAddress {
  readonly url: string;
  readonly origin: string;
}

export function parseServerAddress(input: string): ParsedServerAddress {
  const raw = input.trim();
  if (raw.length === 0) {
    throw new Error('Server address must not be empty');
  }
  const normalized = /^[a-zA-Z][a-zA-Z0-9+.-]*:\/\//.test(raw) ? raw : `https://${raw}`;
  const match = /^(https?):\/\/([^/\s?#]+)(\/.*)?$/.exec(normalized);
  if (!match) {
    throw new Error(`Invalid server address: ${raw}`);
  }
  const scheme = match[1];
  const host = match[2];
  if (host.includes('@')) {
    throw new Error('Server address must not contain credentials');
  }
  const origin = `${scheme}://${host}`;
  return { url: normalized, origin };
}
