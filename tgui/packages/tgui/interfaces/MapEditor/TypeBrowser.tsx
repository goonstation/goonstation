import {
  memo,
  useCallback,
  useEffect,
  useLayoutEffect,
  useMemo,
  useRef,
  useState,
} from 'react';
import { Box, Button, Icon, Input, Section, Stack } from 'tgui-core/components';
import { clamp } from 'tgui-core/math';

import { focusMap } from '../../focus';
import { Sprite } from './BrushIcon';
import { Palette } from './Palette';
import type { Brush } from './types';
import { useEditor } from './useEditor';

type Branch = {
  path: string;
  label: string;
  depth: number;
  searchPath: string;
  index?: number;
  children?: Branch[];
};

export function buildTree(paths: string[]) {
  const roots: Branch[] = [];
  const nodes = new Map<string, Branch>();
  function branch(path: string): Branch {
    const existing = nodes.get(path);
    if (existing) return existing;
    const slash = path.lastIndexOf('/');
    const parent = slash > 0 ? branch(path.slice(0, slash)) : null;
    const node: Branch = {
      path,
      label: path.slice(slash + 1),
      depth: parent ? parent.depth + 1 : 0,
      searchPath: path.toLocaleLowerCase(),
    };
    const siblings = parent ? (parent.children ??= []) : roots;
    siblings.push(node);
    nodes.set(path, node);
    return node;
  }

  // folders can be abstract. only give an index to types DM actually sent
  const types = [...paths].sort().map(branch);
  paths.forEach((path, i) => {
    branch(path).index = i + 1;
  });
  return { roots, types };
}

export function filterTypes(types: Branch[], query: string) {
  const terms = query.toLocaleLowerCase().replace(/\$$/, '').split(/\s+/);
  const suffix = query.endsWith('$') ? terms.pop() : '';
  return types.filter(
    ({ searchPath }) =>
      (!suffix || searchPath.endsWith(suffix)) &&
      terms.every((term) => searchPath.includes(term)),
  );
}

const ROW_HEIGHT = 26;
const ROW_ICON_SIZE = 20;
const OVERSCAN = 4;
const PREVIEW_DELAY_MS = 90;
const firstRow = (top: number) =>
  Math.max(0, Math.floor(top / ROW_HEIGHT) - OVERSCAN);

export const TypeBrowser = () => {
  const { data, act, run } = useEditor();
  const [query, setQuery] = useState('');
  const [palette, setPalette] = useState(false);
  const [expanded, setExpanded] = useState(
    () => new Set(['/turf', '/turf/simulated']),
  );
  const [start, setStart] = useState(0);
  const [highlight, setHighlight] = useState(0);
  const scroll = useRef<HTMLDivElement>(null);
  const { roots, types } = useMemo(() => buildTree(data.paths), [data.paths]);
  const filter = query.trim();
  const rows = useMemo(() => {
    if (filter) return filterTypes(types, filter);
    const result: Branch[] = [];
    const visit = (node: Branch) => {
      result.push(node);
      if (expanded.has(node.path)) node.children?.forEach(visit);
    };
    roots.forEach(visit);
    return result;
  }, [roots, types, expanded, filter]);
  const lastPick = useRef(0);
  useLayoutEffect(() => {
    if (!data.pickId || data.pickId === lastPick.current) return;

    const path = data.brush.path;
    const next = new Set(expanded);
    let parent = '';
    for (const part of path.split('/').slice(1, -1)) {
      parent += '/' + part;
      next.add(parent);
    }
    // wait for the expanded tree before figuring out which row to scroll to
    if (palette || query || next.size !== expanded.size) {
      setPalette(false);
      setQuery('');
      setExpanded(next);
      return;
    }

    lastPick.current = data.pickId;
    const list = scroll.current;
    const index = rows.findIndex((row) => row.path === path);
    if (!list || index < 0) return;
    list.scrollTop = Math.max(
      0,
      (index + 0.5) * ROW_HEIGHT - list.clientHeight / 2,
    );
    setStart(firstRow(list.scrollTop));
  }, [data.pickId, data.brush.path, expanded, palette, query, rows]);

  const visible = useMemo(
    () => rows.slice(start, start + data.previewLimit),
    [rows, start, data.previewLimit],
  );
  // keep two pages so scrolling one row only needs one new icon
  const [icons, setIcons] = useState(() => new Map<string, Brush>());
  useEffect(() => {
    const previews = data.previews;
    if (!previews?.length) return;
    setIcons((current) => {
      const next = new Map(current);
      for (const brush of previews) next.set(brush.path, brush);
      return new Map([...next].slice(-2 * data.previewLimit));
    });
  }, [data.previews, data.previewLimit]);
  // wait for them to stop scrolling before asking for icons
  useEffect(() => {
    if (palette || !data.active) return;
    const page = visible
      .filter(({ index, path }) => index && !icons.has(path))
      .map(({ index }) => index);
    if (!page.length) return;
    const timer = setTimeout(
      () => act('previews', { indices: page }),
      PREVIEW_DELAY_MS,
    );
    return () => clearTimeout(timer);
  }, [visible, icons, palette, data.active, act]);

  const choose = useCallback((path: string) => run('brush', { path }), [run]);
  const toggle = useCallback((path: string) => {
    setExpanded((current) => {
      const next = new Set(current);
      if (!next.delete(path)) next.add(path);
      return next;
    });
  }, []);
  const search = (text: string, showPalette = false) => {
    setQuery(text);
    setHighlight(0);
    setPalette(showPalette);
    setStart(0);
    if (scroll.current) scroll.current.scrollTop = 0;
  };
  const result = !palette && filter && rows[highlight];
  const moveHighlight = (step: number) => {
    const index = clamp(highlight + step, 0, rows.length - 1);
    setHighlight(index);
    const list = scroll.current;
    if (!list) return;
    const top = index * ROW_HEIGHT;
    list.scrollTop = clamp(
      list.scrollTop,
      top + ROW_HEIGHT - list.clientHeight,
      top,
    );
  };

  return (
    <Stack vertical fill>
      <Stack align="center">
        <Button icon="sitemap" selected={!palette} onClick={() => search('')}>
          Tree
        </Button>
        <Button
          icon="th"
          selected={palette}
          onClick={() => search(query, true)}
        >
          Palette
        </Button>
        <Stack.Item grow>
          <Input
            fluid
            value={query}
            placeholder="Filter paths - floor cave"
            onChange={(text) => search(text)}
            onEscape={() => {
              search('');
              focusMap();
            }}
            onKeyDown={(event) => {
              if (!result || !['ArrowDown', 'ArrowUp'].includes(event.key)) {
                return;
              }
              event.preventDefault();
              moveHighlight(event.key === 'ArrowDown' ? 1 : -1);
            }}
            onEnter={() => result && choose(result.path)}
          />
        </Stack.Item>
        {!!query && <Button icon="times" onClick={() => search('')} />}
      </Stack>

      <Stack.Item grow>
        {palette ? (
          <Palette />
        ) : (
          <Section
            fill
            scrollable
            fitted
            ref={scroll}
            onScroll={() => setStart(firstRow(scroll.current?.scrollTop || 0))}
          >
            {!rows.length && (
              <Box color="label">No paths match this filter.</Box>
            )}
            <Box height={ROW_HEIGHT * rows.length + 'px'}>
              <Box height={start * ROW_HEIGHT + 'px'} />
              {visible.map((node, i) => (
                <TreeRow
                  key={node.path}
                  node={node}
                  preview={icons.get(node.path)}
                  filtered={!!filter}
                  highlighted={!!filter && start + i === highlight}
                  selected={node.path === data.brush.path}
                  expanded={expanded.has(node.path)}
                  toggle={toggle}
                  choose={choose}
                />
              ))}
            </Box>
          </Section>
        )}
      </Stack.Item>
    </Stack>
  );
};

type TreeRowProps = {
  node: Branch;
  preview?: Brush;
  filtered: boolean;
  highlighted: boolean;
  selected: boolean;
  expanded: boolean;
  toggle: (path: string) => void;
  choose: (path: string) => void;
};

const TreeRow = memo((props: TreeRowProps) => {
  const { preview, filtered, highlighted, toggle, choose } = props;
  const { path, label, index, children, depth } = props.node;
  return (
    <Stack align="center" height={ROW_HEIGHT + 'px'} minWidth="max-content">
      {!filtered && (
        <Stack.Item width={2 + depth} textAlign="right">
          {children && (
            <Button
              color="transparent"
              icon={props.expanded ? 'chevron-down' : 'chevron-right'}
              onClick={() => toggle(path)}
            />
          )}
        </Stack.Item>
      )}
      <Stack.Item grow>
        <Button
          fluid
          selected={props.selected}
          color={highlighted ? 'default' : 'transparent'}
          tooltip={preview ? preview.name + ' - ' + path : path}
          onClick={() => (index ? choose(path) : toggle(path))}
        >
          {index ? (
            <Sprite brush={preview} size={ROW_ICON_SIZE} />
          ) : (
            <Icon name="folder" />
          )}{' '}
          {!filtered && depth ? label : path}
        </Button>
      </Stack.Item>
    </Stack>
  );
});
