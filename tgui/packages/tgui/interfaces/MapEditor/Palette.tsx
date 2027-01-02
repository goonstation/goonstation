/**
 * @file
 * @copyright 2026
 * @author Sovexe (https://github.com/Sovexe)
 */

import { useState } from 'react';
import { Box, Button, Input, Section, Stack } from 'tgui-core/components';

import { BrushButton } from './BrushIcon';
import { useEditor } from './useEditor';

const paletteLabels: Record<string, string> = {
  '/turf/simulated/floor': 'Sim floor',
  '/turf/unsimulated/floor': 'Unsim floor',
  '/turf/simulated/wall': 'Sim wall',
  '/turf/simulated/wall/auto/supernorn': 'Auto wall',
  '/turf/simulated/wall/auto/reinforced/supernorn': 'Auto R-wall',
  '/turf/unsimulated/wall/generic': 'Unsim wall',
};

export const Palette = () => {
  const { data } = useEditor();
  return (
    <Section fill scrollable>
      <Section title="Pinned brushes">
        <BrushList source="palette" />
      </Section>
      {!!data.recent.length && (
        <Section title="Recent">
          <BrushList source="recent" />
        </Section>
      )}
      <StampSlots />
    </Section>
  );
};

const BrushList = ({ source }: { source: 'palette' | 'recent' }) => {
  const { data, run } = useEditor();
  const pinned = source === 'palette';
  return (
    <Stack wrap>
      {data[source].map((item) => (
        <BrushButton
          key={item.path}
          brush={item}
          selected={item.path === data.brush.path}
          tooltip={pinned ? item.path + ' - Right-click to unpin' : item.path}
          onClick={() => run('brush', { path: item.path, source })}
          onRightClick={
            pinned ? () => run('unpin', { path: item.path }) : undefined
          }
        >
          {paletteLabels[item.path] || item.name}
        </BrushButton>
      ))}
    </Stack>
  );
};

const StampSlots = () => {
  const { data, act, run } = useEditor();
  const [label, setLabel] = useState('');
  return (
    <Section title="Stamps">
      <Stack vertical>
        <Input
          fluid
          maxLength={32}
          value={label}
          placeholder="Name before saving"
          onChange={setLabel}
        />
        {Object.entries(data.slots).map(([key, stamp]) => (
          <Stack key={key} align="center">
            <strong>{key}</strong>
            <Stack.Item grow minWidth={0}>
              <Button
                fluid
                preserveWhitespace
                disabled={!stamp}
                tooltip={'Load stamp - ' + key}
                onClick={() => run('loadStamp', { key })}
              >
                {stamp || 'Empty'}
              </Button>
            </Stack.Item>
            <Button
              icon="save"
              disabled={!data.stamp}
              tooltip={`${stamp ? 'Replace with' : 'Save'} clipboard - Ctrl+${key}`}
              onClick={() => {
                act('saveStamp', { key, label });
                setLabel('');
              }}
            />
            <Button
              icon="times"
              disabled={!stamp}
              tooltip="Delete stamp"
              onClick={() => act('clearStamp', { key })}
            />
          </Stack>
        ))}
        <Box color="label">
          Ctrl+5-9 saves the clipboard. Slots clear on disconnect.
        </Box>
        <Stack wrap>
          <Button icon="folder-open" onClick={() => run('loadPrefab')}>
            Choose prefab
          </Button>
          <Button
            icon="upload"
            tooltip="One z-level, up to 1 MB. Uses editor layers and brush properties."
            onClick={() => run('uploadDmm')}
          >
            Upload DMM
          </Button>
        </Stack>
      </Stack>
    </Section>
  );
};
