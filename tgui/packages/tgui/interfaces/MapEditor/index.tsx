/**
 * @file
 * @license MIT
 */

import { Activity, useEffect, useState } from 'react';
import {
  Box,
  Button,
  Icon,
  NoticeBox,
  NumberInput,
  Stack,
} from 'tgui-core/components';
import { pluralize } from 'tgui-core/string';

import { focusMap, hasWindowFocus } from '../../focus';
import { Pane } from '../../layouts';
import { Help } from './Help';
import { BrushProperties, Variants } from './Properties';
import { Review, ReviewActions } from './Review';
import { TileStack } from './TileStack';
import { TypeBrowser } from './TypeBrowser';
import { toolHints } from './types';
import { useEditor } from './useEditor';

export const MapEditor = () => {
  const { data, button } = useEditor();
  const [help, setHelp] = useState(false);
  const { busy, pending, status } = data;
  const active = !!data.active;
  const [details, setDetails] = useState<number>();
  const batch = !!data.strokes;
  const modal = !!pending && !batch;
  const showReview = !help && (modal || (batch && details === data.reviewId));
  const showEditor = active && !help;
  const editing = showEditor && !modal;
  const undo = batch ? 'Undo queued stroke - Ctrl+Z' : data.undo;
  const pause = active ? 'Return to game - P' : 'Return to editing';
  const showTools = editing && !showReview;
  const showTypes = showTools && !data.inspection && !data.variants;

  useEffect(() => {
    setHelp(false);
    setDetails(undefined);
  }, [data.pickId, modal]);

  // TGUI hides the window on init and Pane doesn't show it again
  useEffect(() => {
    Byond.winset(Byond.windowId, { 'is-visible': true });
    Byond.sendMessage('visible');
    focusMap();
  }, []);

  return (
    <Pane>
      <Pane.Content
        scrollable
        style={{ overflowWrap: 'anywhere' }}
        onMouseLeave={() => {
          // TGUI keeps Space and the arrows while it has focus
          if (
            active &&
            hasWindowFocus() &&
            !document.activeElement?.matches('input, textarea')
          ) {
            focusMap();
          }
        }}
      >
        <Stack vertical fill>
          <Stack align="center" wrap>
            <Stack.Item bold>
              <Icon name="map" /> {help ? 'Editor help' : 'Map Editor'}
            </Stack.Item>
            {button('pause', active ? 'pause' : 'play', pause, {
              content: active ? 'Live' : 'Resume',
              color: active ? 'average' : 'good',
              disabled: busy,
            })}
            <Stack.Item grow />
            {help ? (
              <Button
                icon="arrow-left"
                onClick={() => {
                  setHelp(false);
                  focusMap();
                }}
              >
                Back to editor
              </Button>
            ) : (
              <Stack>
                {button('undo', 'undo', undo || 'Undo - Ctrl+Z', {
                  disabled: !editing || busy || !undo,
                })}
                {button('redo', 'redo', data.redo || 'Redo - Ctrl+Y', {
                  disabled: !editing || !!pending || busy || !data.redo,
                })}
                {button('cancel', 'ban', 'Cancel or deselect - Esc', {
                  disabled: !active || busy,
                })}
                <Button
                  icon="question"
                  tooltip="Map editor help"
                  aria-label="Map editor help"
                  onClick={() => setHelp(true)}
                />
                {button('close', 'times', 'Close editor')}
              </Stack>
            )}
          </Stack>
          {!active && (
            <NoticeBox>
              Editing paused. Resume returns to your last view and selection.
            </NoticeBox>
          )}
          {active && !!data.fixedIconSize && (
            <NoticeBox>
              For map zoom, enable Display &gt; Icon Settings &gt; Stretch to
              fit.
            </NoticeBox>
          )}
          {showEditor && <EditOptions />}
          {editing && <Toolbar />}
          {active && !!pending && (
            <ReviewActions
              expanded={showReview}
              onToggle={() => {
                setHelp(false);
                setDetails(showReview ? undefined : data.reviewId);
              }}
            />
          )}
          <Stack.Item grow minHeight={active || help ? '12rem' : 0}>
            {active && showReview && <Review />}
            {help && <Help />}
            {showTools && !!data.inspection && <TileStack />}
            {showTools && !!data.variants && <Variants key={data.brush.path} />}
            <Activity mode={showTypes ? 'visible' : 'hidden'}>
              <TypeBrowser />
            </Activity>
          </Stack.Item>
          {active && (!help || !!pending) && (
            <Box color={data.blocked ? 'bad' : 'label'}>
              {busy
                ? 'Applying changes...'
                : status || 'Right-click to inspect a tile.'}
            </Box>
          )}
          {editing && <Camera />}
        </Stack>
      </Pane.Content>
    </Pane>
  );
};

const EditOptions = () => {
  const { data, run } = useEditor();
  return (
    <Stack wrap>
      <Button.Checkbox
        checked={data.review}
        disabled={data.busy || !!data.pending}
        onClick={() => run('review')}
        tooltip={
          data.pending
            ? 'Finish the current edit first'
            : 'Queue strokes and apply them together with Y'
        }
      >
        Review
      </Button.Checkbox>
      <Button.Checkbox
        checked={data.skipConfirmations}
        disabled={data.busy}
        onClick={() => run('skipConfirmations')}
        tooltip={`Skip warnings until you close the editor. Review still queues strokes. Fill and Flood still stop above ${data.maxFillTiles} tiles.`}
      >
        Skip confirmations
      </Button.Checkbox>
      <Button.Checkbox
        checked={data.zoomUnlocked}
        disabled={data.busy}
        onClick={() => run('unlockZoom')}
        tooltip="Wider views can cause lag. Locking zoom resets the view to its starting size."
      >
        Unlock zoom
      </Button.Checkbox>
    </Stack>
  );
};

const Toolbar = () => {
  const { data, button, run } = useEditor();
  const { tool, selection, stamp, brushSize } = data;
  const needsGrab = { disabled: !selection };
  const focus = selection
    ? `Focus on ${selection} ${pluralize('tile', selection)} - F`
    : 'Select tiles with Grab';
  const fillLabel = data.borders ? 'Fill selection border' : 'Fill selection';
  const deleteLabel = 'Delete enabled layers - Del';
  const stampOnly = { disabled: !stamp, params: { stamp: true } };
  return (
    <>
      <Box color="label">
        <strong>{[tool, brushSize].filter(Boolean).join(' - ')}</strong> -{' '}
        {toolHints[tool]}
      </Box>
      <Stack wrap>
        {Object.entries(data.layers).map(([layer, on], i) => (
          <Button
            key={layer}
            icon={on ? 'eye' : 'eye-slash'}
            selected={on}
            tooltip={'Toggle ' + layer + ' - Ctrl+' + (i + 1)}
            onClick={() => run('layer', { layer })}
          >
            {layer}
          </Button>
        ))}
        {tool === 'Fill' &&
          button('borders', 'square', 'Border only - B or Ctrl', {
            selected: data.borders,
            content: 'Border',
          })}
      </Stack>
      <BrushProperties />
      {(!!selection || !!stamp || tool === 'Grab') && (
        <Stack align="center" wrap>
          <Stack wrap>
            {button('focusView', 'expand', focus, {
              ...needsGrab,
              content: data.selectionSize || 'Grab',
            })}
            {button('mask', data.mask ? 'lock' : 'unlock', 'Mask - M', {
              ...needsGrab,
              selected: data.mask,
            })}
            {button('copy', 'copy', 'Copy - Ctrl+C', needsGrab)}
            {button('cut', 'cut', 'Cut - Ctrl+X', needsGrab)}
            {tool === 'Fill' && button('paint', 'fill', fillLabel, needsGrab)}
            {button('deleteSelection', 'trash', deleteLabel, needsGrab)}
            {button('export', 'download', 'Export .dmm (no mobs)', needsGrab)}
          </Stack>
          <Stack align="center">
            {!!stamp && <Stack.Item nowrap>Stamp {stamp}</Stack.Item>}
            {button('Clockwise', 'rotate-right', 'Rotate stamp', stampOnly)}
            {button('Mirror', 'arrows-alt-h', 'Mirror stamp', stampOnly)}
            {button('Flip', 'arrows-alt-v', 'Flip stamp vertically', stampOnly)}
          </Stack>
        </Stack>
      )}
    </>
  );
};

const Camera = () => {
  const { data, act, button } = useEditor();
  const [x, y, z] = data.center;
  return (
    <Stack align="center" wrap>
      {button('home', 'crosshairs', 'Return to original camera')}
      {['x', 'y', 'z'].map((axis, i) => (
        <Stack.Item key={axis} nowrap>
          {axis.toUpperCase()}{' '}
          <NumberInput
            value={data.center[i]}
            width={3}
            minValue={1}
            maxValue={data.limits[i]}
            onChange={(value) => act('goto', { x, y, z, [axis]: value })}
          />
        </Stack.Item>
      ))}
      <Stack.Item grow />
      <Stack>
        {button('level', 'arrow-down', 'Z-level down')}
        {button('level', 'arrow-up', 'Z-level up', { params: { up: true } })}
        {button('zoom', 'search-minus', 'Zoom out', {
          disabled: data.zoom === data.maxZoom,
          params: { out: true },
        })}
        {button('zoom', 'search-plus', 'Zoom in', {
          disabled: data.zoom === 1,
        })}
      </Stack>
    </Stack>
  );
};
