import { originalPositionFor, TraceMap } from '@jridgewell/trace-mapping';

const traceMaps: Record<string, Promise<TraceMap | undefined>> = {};

function loadTraceMap(mapUrl: string): Promise<TraceMap | undefined> {
  traceMaps[mapUrl] ??= fetch(mapUrl)
    .then((response) => (response.ok ? response.json() : undefined))
    .then((json) => (json ? new TraceMap(json) : undefined))
    .catch(() => undefined);
  return traceMaps[mapUrl];
}

function compactSourcePath(source: string): string {
  return source.replace(/^webpack:\/\/\/?/, '').replace(/.*node_modules\//, '');
}

export async function retraceStack(stack: string): Promise<string> {
  const sourceMaps = Byond.sourceMaps;
  if (!sourceMaps) {
    return stack;
  }
  let retraced = stack;
  for (const [bundleUrl, mapUrl] of Object.entries(sourceMaps)) {
    if (!stack.includes(bundleUrl)) {
      continue;
    }
    const traceMap = await loadTraceMap(mapUrl);
    if (!traceMap) {
      continue;
    }
    const location = new RegExp(
      `${bundleUrl.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')}:(\\d+):(\\d+)`,
      'g',
    );
    retraced = retraced.replace(location, (match, line, column) => {
      // stack columns count from 1, source map columns from 0
      const original = originalPositionFor(traceMap, {
        line: Number(line),
        column: Number(column) - 1,
      });
      if (!original.source) {
        return match;
      }
      return `${compactSourcePath(original.source)}:${original.line}:${original.column + 1}`;
    });
  }
  return retraced;
}
