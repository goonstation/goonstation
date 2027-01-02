/**
 * @file
 * @copyright 2026
 * @author Sovexe (https://github.com/Sovexe)
 */

import { type ComponentProps, useCallback } from 'react';
import { Button } from 'tgui-core/components';

import { useBackend } from '../../backend';
import { focusMap } from '../../focus';
import type { Data } from './types';

type ActionOptions = Pick<
  ComponentProps<typeof Button>,
  'content' | 'color' | 'selected' | 'disabled'
> & {
  params?: object;
};

export function useEditor() {
  const { data, act } = useBackend<Data>();
  const run = useCallback(
    (action: string, params?: object) => {
      act(action, params);
      if (action !== 'variables') focusMap();
    },
    [act],
  );
  const button = (
    action: string,
    icon: string,
    tooltip: string,
    { params, ...props }: ActionOptions = {},
  ) => (
    <Button
      icon={icon}
      tooltip={tooltip}
      aria-label={props.content ? undefined : tooltip}
      onClick={() => run(action, params)}
      {...props}
    />
  );
  return { data, act, run, button };
}
