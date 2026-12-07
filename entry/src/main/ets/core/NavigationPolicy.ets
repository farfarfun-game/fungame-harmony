export type NavDecision = 'allow' | 'external' | 'deny';

const SAFE_EXTERNAL_PREFIXES: readonly string[] = ['https://', 'http://', 'mailto:', 'tel:'];

export function evaluateNavigation(targetUrl: string, allowedOrigin: string): NavDecision {
  const trimmed = targetUrl.trim();
  if (trimmed.startsWith(`${allowedOrigin}/`) || trimmed === allowedOrigin) {
    return 'allow';
  }
  for (const prefix of SAFE_EXTERNAL_PREFIXES) {
    if (trimmed.startsWith(prefix)) {
      return 'external';
    }
  }
  return 'deny';
}
