/**
 * @file
 * @copyright 2026
 * @author Sovexe (https://github.com/Sovexe)
 */

import type { Data } from './types';

export const tabs = ['Hotkeys', 'Build', 'Move', 'View', 'Review'] as const;

const hotkeys = {
  Tools: {
    Add: '1',
    Fill: '2',
    Grab: '3',
    Move: '4',
    Pick: 'Hold S',
    Delete: 'Hold D',
    Replace: 'Hold R',
    'Pick the turf with Pick active': 'Shift+click',
    'Replace in Add or Fill': 'Alt+click / Alt+drag',
    'Include turfs in Delete': 'Alt+click / Alt+drag',
    'Fill the border only': 'Ctrl+drag',
    'Toggle border mode': 'B',
    'Limit edits to the selection': 'M',
    'Inspect tile or cancel preview': 'Right-click',
    'Cycle through stacked objects': 'Alt+wheel',
  },
  Brushes: {
    'Swap brushes': 'X',
    'Resize brush': 'Ctrl+wheel or Ctrl +/-',
    'Round or square brush': 'C',
    'Set direction': 'Numpad 1-9',
    'Reset direction and offsets': 'Numpad 5',
    'Load brush': 'Alt+1-8',
    'Save brush': 'Alt+Shift+1-8',
    'Save to slot': 'Shift+click slot',
    'Pick from stack': 'Shift+click item',
    'Unpin brush': 'Right-click pin',
  },
  'Move and transform': {
    'Rotate left': 'Q',
    'Rotate right': 'E',
    Mirror: 'H',
    Flip: 'V',
    'Adjust pixel offset in Move': 'Alt+drag',
    'Nudge prop or brush by one pixel': 'Alt+arrows',
    'Move objects one tile in Grab': 'Alt+arrows',
    'Nudge five pixels or tiles': 'Alt+Shift+arrows',
  },
  'Grab and paste': {
    'Move objects': 'Drag inside selection',
    'Include enabled turfs and areas': 'Alt+drag',
    'Resize selection': 'Shift+drag',
    'Duplicate selection': 'Ctrl+drag',
    'Delete enabled objects and turfs': 'Delete',
    'Cancel and deselect': 'Ctrl+D',
    Copy: 'Ctrl+C',
    Cut: 'Ctrl+X',
    'Paste from southwest corner': 'Ctrl+V',
    'Save stamp': 'Ctrl+5-9',
    'Load stamp': '5-9',
  },
  Camera: {
    Pan: 'Space+drag or middle-drag',
    'Pan one tile': 'Arrows',
    'Pan five tiles': 'Shift+arrows',
    'Change z-level': 'Ctrl+Up / Ctrl+Down',
    'Zoom at pointer': 'Wheel',
    'Zoom at center': '+ / -',
    'Focus selection, tile or edit': 'F',
    'Toggle areas': 'Ctrl+1',
    'Toggle turfs': 'Ctrl+2',
    'Toggle objects': 'Ctrl+3',
    'Toggle mobs': 'Ctrl+4',
    Grid: 'G',
    Lighting: 'L',
    'Hide or show map buttons': '0',
    'Pause editing': 'P',
  },
  'Review and history': {
    'Apply or confirm warnings': 'Y',
    'Remove last queued stroke': 'Z / Ctrl+Z',
    'Back out or discard pending edits': 'Esc',
    'Undo applied edit': 'Ctrl+Z',
    Redo: 'Ctrl+Y / Ctrl+Shift+Z',
  },
  'Type search': {
    'Highlight result': 'Up / Down',
    'Choose result': 'Enter',
    'Clear search and focus map': 'Esc',
    'Match end of path': '$',
  },
};

type Topic = {
  tab: (typeof tabs)[number];
  title: string;
  steps: [
    action: string,
    keys: string,
    icon?: string | { name: string },
    tip?: string,
  ][];
};

export function topics(data: Data, tab: string): Topic[] {
  if (tab === 'Hotkeys') {
    return Object.entries(hotkeys).map(([title, bindings]) => ({
      tab,
      title,
      steps: Object.entries(bindings),
    }));
  }
  const confirmations = data.skipConfirmations
    ? `Review still queues strokes. Fill and Flood still stop above ${data.maxFillTiles} tiles per stroke.`
    : `Large edits, area changes and mob spawns open review automatically. Warnings start above ${data.maxTiles} tiles, ${data.maxObjects} object changes or ${data.maxMobs} mobs. A replacement counts twice.`;

  // prettier-ignore
  const sections: Topic[] = [
    { tab: 'Build', title: 'Build a room', steps: [
      ['Fill the floor', hotkeys.Tools.Fill, 'Fill',
        'Open Palette and choose Sim floor. Press 2 for Fill, then drag a 5 x 5 square or click two opposite corners.'],
      ['Draw the walls', 'Ctrl+drag', 'Border',
        'Choose Auto wall. Hold Ctrl and drag over the same square to paint just the edges. Press B to keep border mode on.'],
      ['Make an opening', hotkeys.Tools.Add, 'Add',
        'Press 1 for Add. Choose Sim floor again and click the middle tile of the bottom wall.'],
      ['Place the airlock', 'Click', { name: 'door-closed' },
        'Choose airlock from Palette and click the floor tile in the gap. A wall under the door would still block you.'],
    ] },
    { tab: 'Build', title: 'Edit existing tiles', steps: [
      ['Pick a brush', hotkeys.Tools.Pick, 'Pick',
        'Hold S and click a prop to copy its facing and offsets. Shift-click with Pick selected or S held to sample the turf.'],
      ['Replace a prop', hotkeys.Tools.Replace, 'Replace',
        'Choose a new brush, then hold R and click the old prop. In Add, Alt-click does the same thing.'],
      ['Delete a prop', hotkeys.Tools.Delete, 'Delete',
        'Hold D and click one prop. Drag or widen the brush to delete whole stacks. Hold Alt to include turfs. Large deletes mark tiles in red.'],
      ['Draw a line', 'Drag', 'Line',
        'Click two endpoints or drag between them.'],
      ['Flood a region', 'Click', 'Flood',
        'Hover to preview connected turfs of the same type in this area. Click to fill. To contain it, Grab a rectangle and press M first.'],
      ['Fill limits', 'Fill / Flood', { name: 'exclamation-triangle' },
        `Hover previews stop at ${data.maxTiles} tiles for Flood. Above ${data.maxFillTiles} tiles, Fill and Flood cancel the entire stroke, even with Skip confirmations on.`],
    ] },
    { tab: 'Build', title: 'Set up a brush', steps: [
      ['Find a type', 'Enter', { name: 'search' },
        'Try "storage crate$" to find paths ending in crate. Use the arrows to highlight a result and Enter to pick it.'],
      ['Resize', 'Ctrl+wheel', 'Larger',
        'Hold Ctrl and scroll or press + or - to resize the brush. C switches between square and round.'],
      ['Change facing', hotkeys.Brushes['Set direction'], { name: 'compass' },
        'Use the numpad to face the brush. Numpad 5 resets facing and pixel offsets. Hold Alt+arrows to shift an object brush.'],
      ['Swap brushes', hotkeys.Brushes['Swap brushes'], 'Previous',
        'Switch between the last two brushes and their settings.'],
      ['Recall a slot', hotkeys.Brushes['Load brush'], { name: 'save' },
        'Alt+1-8 loads a brush. Shift-click a slot or use Alt+Shift+1-8 to save. A red corner marks an unsimulated turf.'],
      ['Sprite and tint', 'Palette icon', { name: 'palette' },
        'Choose a sprite for your object, then click Tint to pick a color.'],
      ['Pin a brush', 'Palette', { name: 'thumbtack' },
        'Pin the brush and its settings with the thumbtack. Right-click a pin to remove it.'],
    ] },
    { tab: 'Move', title: 'Move one object', steps: [
      ['Select a prop', hotkeys.Tools.Move, 'Move',
        'Press 4 for Move. Click to select a prop or drag it to another tile. Esc clears the outline.'],
      ['Inspect a stack', 'Right-click', { name: 'layer-group' },
        'Right-click a tile to see its stack. Alt+wheel cycles through props. Click a swatch to target a prop or Shift-click to pick it as a brush.'],
      ['Nudge a prop', 'Alt+drag / Alt+arrows', { name: 'arrows-alt' },
        'With Move, Alt+drag a prop to adjust its position within the tile. Tap Alt+arrows to nudge it one pixel, or Alt+Shift+arrows for five.'],
      ['Rotate or flip', 'Q / E / H / V', 'Clockwise',
        'Q/E turn left and right. H mirrors, V flips. Works on props, brushes, selections and stamps.'],
    ] },
    { tab: 'Move', title: 'Work with a selection', steps: [
      ['Grab a rectangle', hotkeys.Tools.Grab, 'Grab',
        'Press 3 and drag to select. Drag inside to move objects. Alt+drag includes enabled turfs and areas. Vacated turfs become space.'],
      ['Nudge a selection', 'Alt+arrows', { name: 'arrows-alt' },
        'With Grab, tap Alt+arrows to move objects one tile at a time. Alt+Shift+arrows moves five tiles.'],
      ['Resize the selection', hotkeys['Grab and paste']['Resize selection'], { name: 'expand' },
        'Shift+drag a corner to resize. Ctrl+drag inside duplicates the selection.'],
      ['Mask the selection', hotkeys.Tools['Limit edits to the selection'], 'Mask',
        'Paint or delete only inside the purple outline. Press M again to unlock.'],
      ['Replace in selection', 'Right-click', 'Replace',
        'Choose a new brush, right-click an example of the old type and click Replace in selection. Only exact matches inside the outline change.'],
      ['Delete selection', 'Delete', 'deleteSelection',
        'Remove the enabled objects and turfs. Ctrl+D deselects without deleting.'],
    ] },
    { tab: 'Move', title: 'Copy and stamp', steps: [
      ['Load a stamp', 'Palette > Stamps', { name: 'upload' },
        'Choose a prefab or upload a single-level .dmm. Check the preview and toggle layers before placing it. Only existing areas and editor-supported types and properties carry over. Turn off Mobs to skip spawns.'],
      ['Copy or cut', 'Ctrl+C / Ctrl+X', 'Copy',
        'Disable Turfs to copy just the furnishings. Copies omit mobs and container contents.'],
      ['Paste a stamp', hotkeys['Grab and paste']['Paste from southwest corner'], 'Paste',
        'Click the southwest corner to place each copy. Press Esc to finish.'],
      ['Save a stamp', hotkeys['Grab and paste']['Save stamp'], { name: 'save' },
        'Ctrl+5-9 saves a stamp. Press 5-9 to load it. Saved stamps last until you disconnect.'],
      ['Export a map', 'Download', { name: 'download' },
        'Save the selection as a .dmm file. Export uses the same layers as Copy.'],
    ] },
    { tab: 'View', title: 'Navigate the map', steps: [
      ['Pan the camera', 'Space+drag', { name: 'hand-paper' },
        'Hold Space and drag or use the middle mouse button to drag. Hold arrows to pan, even while drawing. Shift+arrows moves five tiles per step.'],
      ['Focus', 'F', 'focusView',
        'Jump to the selection, inspected tile or pending edit. During review, F finds the first problem tile.'],
      ['Change z-level', 'Ctrl+Up / Down', { name: 'arrows-alt-v' },
        'Hold Ctrl and press Up or Down to change levels. Use the coordinate fields to jump to an exact tile.'],
      ['Zoom', 'Wheel', { name: 'search-plus' },
        'Wheel zooms at the pointer. + and - zoom at the center. Unlock zoom adds two wider views that may lag. Locking resets zoom.'],
    ] },
    { tab: 'View', title: 'Control what you see', steps: [
      ['Toggle layers', 'Ctrl+1-4', { name: 'eye' },
        'Ctrl+1 shows the map icons for each area. Ctrl+2 toggles turfs, Ctrl+3 objects and Ctrl+4 mobs. Layers also control what you can edit and copy.'],
      ['Grid', hotkeys.Camera.Grid, 'Grid', 'Show or hide tile boundaries.'],
      ['Lighting', hotkeys.Camera.Lighting, 'Bright',
        'Preview normal lighting. Hiding Objects also hides lighting.'],
      ['Hide the HUD', hotkeys.Camera['Hide or show map buttons'], { name: 'eye-slash' },
        'Toggle both rows of map buttons.'],
      ['Pause editing', hotkeys.Camera['Pause editing'], { name: 'pause' },
        'Return to your character. Pausing cancels pending edits. Click Resume to keep editing.'],
    ] },
    { tab: 'Review', title: 'Apply several edits together', steps: [
      ['Queue changes', 'Review', { name: 'clipboard-check' },
        'Turn on Review, paint or delete across several strokes, then check Details before applying.'],
      ['Remove a stroke', 'Z', 'Undo',
        'Undo the last queued stroke. Ctrl+Z works too.'],
      ['Discard the batch', 'Esc', 'Cancel',
        'Cancel all queued edits. Right-click also cancels an automatic review.'],
      ['Apply the batch', 'Y', 'Apply',
        'Apply all strokes as one edit. To confirm a warning, press Y again or use the panel. F finds a blocked tile.'],
      ['Skip confirmations', data.skipConfirmations ? 'On' : 'Off', { name: 'exclamation-triangle' },
        confirmations],
    ] },
    { tab: 'Review', title: 'Undo and redo', steps: [
      ['Undo an edit', 'Ctrl+Z', 'Undo',
        'Undo skips displaced objects. It cannot reverse mob spawns, lost contents, atmosphere or triggered effects.'],
      ['Redo an edit', 'Ctrl+Y', 'Redo',
        'Redo repeats only what Undo restored. Ctrl+Shift+Z also works. Closing the editor clears history.'],
    ] },
  ];
  return sections.filter((section) => section.tab === tab);
}
