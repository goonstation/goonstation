/**
 * @file
 * @copyright 2026
 * @author Sovexe (https://github.com/Sovexe)
 */

import type { BooleanLike } from 'tgui-core/react';

export const toolHints = {
  Add: 'Alt-click to replace the prop under the cursor.',
  Fill: 'Drag or click twice. Ctrl border, Alt replace, M masks a selection.',
  Grab: 'Drag objects. Alt adds turfs, Ctrl copies, Shift resizes.',
  Move: 'Click to select. Drag to move. Alt+drag or Alt+arrows shift pixels. Alt+wheel cycles.',
  Pick: 'Sample a prop to reveal it in the tree. Shift picks the turf.',
  Delete: 'Click one, drag or widen for stacks. Alt adds turfs.',
  Replace: 'Swap the prop under the cursor or repaint a turf.',
  Line: 'Drag or click two endpoints to draw a straight line.',
  Flood:
    'Fill connected matching turfs in this area. Grab and M limit the spread.',
  Paste: 'Place the southwest corner. Q/E turns, H/V flips.',
};

export type Brush = {
  path: string;
  name: string;
  icon: string | null;
  state: string | null;
  dir: number;
  tint?: string | null;
};

export interface Data {
  active: BooleanLike;
  fixedIconSize: BooleanLike;
  busy: BooleanLike;
  status: string | null;
  tool: keyof typeof toolHints;
  toolbarIcon: string;
  pickId: number;
  brush: Brush & { x: number; y: number };
  variants: string[] | null;
  direction: number;
  previewLimit: number;
  previews?: Brush[];
  palette: Brush[];
  recent: Brush[];
  paths: string[];
  layers: Record<string, BooleanLike>;
  borders: BooleanLike;
  mask: BooleanLike;
  brushSize: string | null;
  review: BooleanLike;
  skipConfirmations: BooleanLike;
  selection: number;
  selectionSize: string | null;
  stamp: string | null;
  slots: Record<string, string>;
  inspection: string | null;
  stack: (Brush & {
    id: string;
    x: number;
    y: number;
    targeted: BooleanLike;
  })[];
  undo: string | null;
  redo: string | null;
  pending: string | null;
  replay: 'Undo' | 'Redo' | null;
  warnings: Record<string, number> | null;
  reviewId: number;
  strokes: number;
  blocked: BooleanLike;
  summary: Record<string, number> | null;
  affected: number;
  changes: number;
  destructive: BooleanLike;
  mobSpawns: BooleanLike;
  center: [number, number, number];
  limits: [number, number, number];
  zoom: number;
  maxZoom: number;
  zoomUnlocked: BooleanLike;
  maxTiles: number;
  maxFillTiles: number;
  maxObjects: number;
  maxMobs: number;
}
