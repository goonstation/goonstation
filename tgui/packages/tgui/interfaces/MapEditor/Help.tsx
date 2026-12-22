/**
 * @file
 * @copyright 2026
 * @author Sovexe (https://github.com/Sovexe)
 */

import { Fragment, useState } from 'react';
import { Box, DmIcon, Icon, Section, Stack, Tabs } from 'tgui-core/components';

import { TILE_SIZE } from './BrushIcon';
import { tabs, topics } from './helpTopics';
import { useEditor } from './useEditor';

const iconSize = TILE_SIZE + 'px';

export const Help = () => {
  const { data } = useEditor();
  const [tab, setTab] = useState<(typeof tabs)[number]>(tabs[0]);

  return (
    <Stack vertical fill>
      <Tabs fluid>
        {tabs.map((name) => (
          <Tabs.Tab
            key={name}
            selected={tab === name}
            onClick={() => setTab(name)}
          >
            {name}
          </Tabs.Tab>
        ))}
      </Tabs>
      <Stack.Item grow>
        <Section fill scrollable key={tab}>
          {topics(data, tab).map(({ title, steps }) => (
            <Section key={title} title={title}>
              <Stack vertical>
                {steps.map(([action, keys, icon, tip], index) => (
                  <Fragment key={action}>
                    {icon && index > 0 && <Stack.Divider />}
                    <Stack align="center">
                      {icon && (
                        <Stack.Item basis={iconSize} textAlign="center">
                          {typeof icon === 'string' ? (
                            <DmIcon
                              icon={data.toolbarIcon}
                              icon_state={icon}
                              width={iconSize}
                              height={iconSize}
                            />
                          ) : (
                            <Icon {...icon} />
                          )}
                        </Stack.Item>
                      )}
                      <Stack.Item grow basis={0}>
                        <Stack wrap>
                          <Stack.Item grow bold={!!icon}>
                            {action}
                          </Stack.Item>
                          <Box as="kbd" bold color="teal" nowrap={!!icon}>
                            {keys}
                          </Box>
                        </Stack>
                        {tip && <Box color="label">{tip}</Box>}
                      </Stack.Item>
                    </Stack>
                  </Fragment>
                ))}
              </Stack>
            </Section>
          ))}
        </Section>
      </Stack.Item>
    </Stack>
  );
};
