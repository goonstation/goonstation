/**
 * @file
 * @copyright 2026
 * @author Sovexe (https://github.com/Sovexe)
 */

import { useState } from 'react';
import { Button, Section, Stack } from 'tgui-core/components';

import { BrushInfo, PositionEditor } from './Properties';
import { useEditor } from './useEditor';

export const TileStack = () => {
  const { data, button } = useEditor();
  const targetHint = 'Target for Move, Pick, Delete and Replace';
  const replaceHint = 'Replace this exact type throughout the selection';
  const [editing, setEditing] = useState('');
  return (
    <Section
      fill
      scrollable
      title={'Tile ' + data.inspection}
      buttons={button('dismiss', 'times', 'Back to types')}
    >
      <Stack vertical zebra>
        {data.stack.map((item) => {
          const { id, path, targeted } = item;
          const kind = path.split('/')[1];
          const object = kind === 'obj';
          const replaceable =
            (object || kind === 'turf') &&
            data.brush.path.startsWith('/' + kind + '/');
          const replaceAll = !!data.selection && replaceable;
          const params = { id };
          return (
            <Stack.Item key={id}>
              <Stack align="center">
                <BrushInfo item={item} />
                <Stack>
                  {button('pick', 'eye-dropper', 'Sample brush', { params })}
                  {button('variables', 'list', 'View variables', { params })}
                  {object && (
                    <Button
                      icon="arrows-alt"
                      selected={editing === id}
                      tooltip="Quick edit"
                      onClick={() => setEditing(editing === id ? '' : id)}
                    />
                  )}
                </Stack>
              </Stack>
              {editing === id && object && <PositionEditor item={item} />}
              {(object || replaceAll) && (
                <Stack justify="end" wrap>
                  {replaceAll &&
                    button('replaceAll', 'exchange-alt', replaceHint, {
                      params,
                      content: 'Replace in selection',
                    })}
                  {object && (
                    <>
                      {button('focus', 'crosshairs', targetHint, {
                        params,
                        selected: targeted,
                        content: targeted ? 'Targeted' : 'Target',
                      })}
                      {button('replace', 'repeat', 'Replace this object', {
                        params,
                        disabled: !replaceable,
                        content: 'Replace',
                      })}
                      {button('delete', 'trash', 'Delete this object', {
                        params,
                        color: 'bad',
                      })}
                    </>
                  )}
                </Stack>
              )}
            </Stack.Item>
          );
        })}
      </Stack>
    </Section>
  );
};
