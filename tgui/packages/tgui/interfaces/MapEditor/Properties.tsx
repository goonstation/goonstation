/**
 * @file
 * @copyright 2026
 * @author Sovexe (https://github.com/Sovexe)
 */

import { useState } from 'react';
import {
  Box,
  Button,
  ColorBox,
  Input,
  NumberInput,
  Section,
  Stack,
} from 'tgui-core/components';

import { ByondDir, DIR_TO_ANGLE } from '../../common/directions';
import { BrushButton, Sprite, TILE_SIZE } from './BrushIcon';
import type { Brush, Data } from './types';
import { useEditor } from './useEditor';

const directions = [
  [ByondDir.Northwest, ByondDir.North, ByondDir.Northeast],
  [ByondDir.West, ByondDir.None, ByondDir.East],
  [ByondDir.Southwest, ByondDir.South, ByondDir.Southeast],
];

type Positioned = Data['brush'] | Data['stack'][number];

export const PositionEditor = ({ item }: { item: Positioned }) => {
  const { data, act, run } = useEditor();
  const placed = 'id' in item;
  const direction = placed ? item.dir : data.direction;
  const update = (patch: { direction?: number; x?: number; y?: number }) => {
    const next = { x: item.x, y: item.y, direction, ...patch };
    if (placed) act('adjust', { id: item.id, ...next });
    else run('position', next);
  };
  const reset = { direction: placed ? item.dir : 0, x: 0, y: 0 };
  return (
    <Stack align="center" justify="end">
      {item.path.startsWith('/obj/') && (
        <Stack vertical>
          {(['x', 'y'] as const).map((axis) => (
            <Stack key={axis} align="center">
              <Box color="label">{axis.toUpperCase()}</Box>
              <NumberInput
                width={4}
                value={item[axis]}
                minValue={-TILE_SIZE}
                maxValue={TILE_SIZE}
                onChange={(value) => update({ [axis]: value })}
              />
            </Stack>
          ))}
        </Stack>
      )}
      <Stack vertical>
        {directions.map((row) => (
          <Stack key={row[0]}>
            {row.map((dir) => (
              <Button
                key={dir}
                icon={dir ? 'arrow-up' : 'circle'}
                iconRotation={DIR_TO_ANGLE[dir]}
                tooltip={dir ? ByondDir[dir] : 'Reset facing and offsets'}
                selected={dir === (direction || 0)}
                onClick={() => update(dir ? { direction: dir } : reset)}
              />
            ))}
          </Stack>
        ))}
      </Stack>
    </Stack>
  );
};

export const BrushInfo = ({ item }: { item: Brush }) => (
  <>
    <Sprite brush={item} />
    <Stack.Item grow minWidth={0}>
      <Box bold>
        {item.tint && <ColorBox color={item.tint} />} {item.name}
      </Box>
      <Box color="label">{item.path}</Box>
    </Stack.Item>
  </>
);

export const BrushProperties = () => {
  const { data, button } = useEditor();
  const { brush, variants, tool } = data;
  const isObject = brush.path.startsWith('/obj/');
  const isArea = brush.path.startsWith('/area');
  const pinned = data.palette.some((item) => item.path === brush.path);
  const pin = pinned ? 'Unpin from palette' : 'Pin brush and settings';
  return (
    <Section>
      <Stack vertical>
        <Stack align="center">
          <BrushInfo item={brush} />
          {!isArea && (
            <Stack vertical>
              {isObject &&
                button('variants', 'palette', 'Sprite and tint', {
                  selected: !!variants,
                })}
              {button('pin', 'thumbtack', pin, { selected: pinned })}
            </Stack>
          )}
          {!isArea && <PositionEditor item={brush} />}
        </Stack>
        {isObject &&
          ['Add', 'Fill', 'Line', 'Replace', 'Flood'].includes(tool) && (
            <Box color="label">
              Hold Alt+arrows to nudge 1 px. Add Shift for 5 px.
            </Box>
          )}
      </Stack>
    </Section>
  );
};

const VARIANT_LIMIT = 80;

export const Variants = () => {
  const { data, run, button } = useEditor();
  const { brush, variants } = data;
  const [filter, setFilter] = useState('');
  const query = filter.trim().toLocaleLowerCase();
  const states =
    variants?.filter(
      (state) => !query || state.toLocaleLowerCase().includes(query),
    ) ?? [];
  return (
    <Section
      fill
      title="Object appearance"
      buttons={
        <>
          <Button icon="undo" onClick={() => run('style', { reset: true })}>
            Reset
          </Button>
          {button('variants', 'times', 'Back to types')}
        </>
      }
    >
      <Stack vertical fill>
        <Stack align="center">
          <Button icon="palette" onClick={() => run('tint')}>
            Tint {brush.tint && <ColorBox color={brush.tint} />}
          </Button>
          <Stack.Item grow>
            <Input
              fluid
              value={filter}
              placeholder="Filter icon states"
              onChange={setFilter}
            />
          </Stack.Item>
        </Stack>
        <Stack.Item grow overflowY="auto">
          <Stack wrap>
            {states.slice(0, VARIANT_LIMIT).map((state) => (
              <BrushButton
                key={state}
                brush={{ ...brush, state }}
                selected={(brush.state || '') === state}
                tooltip={state || 'Default'}
                onClick={() => run('style', { state })}
              >
                {state || 'Default'}
              </BrushButton>
            ))}
          </Stack>
          {states.length > VARIANT_LIMIT && (
            <Box color="label">
              Showing the first {VARIANT_LIMIT} states. Filter to narrow the
              list.
            </Box>
          )}
          {!states.length && <Box color="label">No matching icon states.</Box>}
        </Stack.Item>
      </Stack>
    </Section>
  );
};
