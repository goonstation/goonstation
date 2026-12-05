/**
 * @file
 * @copyright 2026 glowbold
 * @author glowbold (https://github.com/pgmzeta)
 * @license ISC
 */

import { useState } from 'react';
import { useBackend, useSharedState } from 'tgui/backend';
import { Window } from 'tgui/layouts';
import {
  Button,
  Icon,
  NumberInput,
  Section,
  Stack,
  Tabs,
  Tooltip,
} from 'tgui-core/components';

import {
  Reagent,
  ReagentContainer,
  ReagentGraph,
  ReagentList,
} from './common/ReagentInfo';

interface ChemVendorData {
  container: ReagentContainer;
  network: ReagentContainer;
  dispensed_types: Record<string, string>; // static
  chem_library: Record<string, string>; // static
}

export const ChemicalStorage = () => {};

export const ChemVendor = () => {
  const { data, act } = useBackend<ChemVendorData>();
  const { container, network, dispensed_types, chem_library } = data;

  const [fill_volume, set_fill_volume] = useSharedState('fill_volume', 25);

  const [dispense_count, set_dispense_count] = useState(5);
  const [dispense_volume, set_dispense_volume] = useState(25);
  const [dispense_type, set_dispense_type] = useState('');

  const [current_tab, set_tab] = useState<string>('fill');
  return (
    <Window width={600} height={600}>
      <Window.Content>
        <Tabs fluid align="center" fontSize={1.4} fontWeight="bold">
          <Tabs.Tab
            selected={current_tab === 'fill'}
            onClick={() => {
              set_tab('fill');
            }}
          >
            Refill Container
          </Tabs.Tab>
          <Tabs.Tab
            selected={current_tab === 'dispense'}
            onClick={() => {
              set_tab('dispense');
            }}
          >
            Dispense Consumable
          </Tabs.Tab>
          <Tabs.Tab
            selected={current_tab === 'storage'}
            onClick={() => {
              set_tab('storage');
            }}
          >
            Network Storage
          </Tabs.Tab>
        </Tabs>
        {current_tab === 'fill' && (
          <Section>
            <Section
              title={
                container ? 'Refill ' + container.name : 'Insert Container'
              }
              minHeight={11}
              buttons={
                <Button
                  color="green"
                  icon="eject"
                  onClick={() => act('eject')}
                  disabled={!container}
                >
                  Eject
                </Button>
              }
            >
              {!!container && (
                <Stack vertical>
                  <Stack.Item>
                    Volume:{' '}
                    <NumberInput
                      value={fill_volume}
                      format={(value) => value + 'u'}
                      minValue={1}
                      maxValue={200}
                      step={1}
                      onChange={(value) => set_fill_volume(value)}
                    />
                  </Stack.Item>
                  <Stack.Item>
                    <ReagentGraph container={container} />
                  </Stack.Item>
                </Stack>
              )}
            </Section>
            <Section title="Available Reagents" scrollable>
              <Stack wrap>
                {network &&
                  network.contents?.map((reagent: Reagent) => (
                    <Stack.Item width="32%" key={reagent.id}>
                      <Tooltip content={chem_library[reagent.name]}>
                        <Button
                          className="chem-dispenser__dispense-buttons"
                          align="left"
                          width="100%"
                          m={0.3}
                          onClick={() =>
                            act('fill', {
                              reagent_id: reagent.id,
                              volume: fill_volume,
                            })
                          }
                        >
                          <Icon
                            color={`rgba(${reagent.colorR},${reagent.colorG},${reagent.colorB}, 1)`}
                            name={'circle'}
                            style={{
                              textShadow: '0 0 3px #000',
                            }}
                            mr={1}
                          />
                          {reagent.name}
                        </Button>
                      </Tooltip>
                    </Stack.Item>
                  ))}
              </Stack>
            </Section>
          </Section>
        )}
        {current_tab === 'dispense' && (
          <Section>
            <Section title="Packaging Type" minHeight={11}>
              <Stack vertical>
                <Stack.Item>
                  <Stack>
                    <Stack.Item>
                      Volume per Item:
                      <NumberInput
                        value={dispense_volume}
                        format={(value) => value + 'u'}
                        minValue={1}
                        maxValue={30}
                        step={1}
                        onChange={(value) => set_dispense_volume(value)}
                      />
                    </Stack.Item>
                    <Stack.Item>
                      Number of Items:
                      <NumberInput
                        value={dispense_count}
                        minValue={1}
                        maxValue={10}
                        step={1}
                        onChange={(value) => set_dispense_count(value)}
                      />
                    </Stack.Item>
                  </Stack>
                </Stack.Item>
                <Stack.Item>
                  <Stack>
                    {Object.keys(dispensed_types).map((k) => (
                      <Stack.Item key={k}>
                        <Button
                          onClick={() => set_dispense_type(k)}
                          selected={dispense_type === k}
                        >
                          {k}
                        </Button>
                      </Stack.Item>
                    ))}
                  </Stack>
                </Stack.Item>
              </Stack>
            </Section>
            <Section title="Available Reagents" scrollable>
              <Stack wrap>
                {network &&
                  network.contents?.map((reagent: Reagent) => (
                    <Stack.Item width="32%" key={reagent.id}>
                      <Tooltip content={chem_library[reagent.name]}>
                        <Button
                          className="chem-dispenser__dispense-buttons"
                          align="left"
                          width="100%"
                          m={0.3}
                          onClick={() =>
                            act('dispense', {
                              reagent_id: reagent.id,
                              volume: dispense_volume,
                              count: dispense_count,
                              vend_type: dispense_type,
                            })
                          }
                        >
                          <Icon
                            color={`rgba(${reagent.colorR},${reagent.colorG},${reagent.colorB}, 1)`}
                            name={'circle'}
                            style={{
                              textShadow: '0 0 3px #000',
                            }}
                            mr={1}
                          />
                          {reagent.name}
                        </Button>
                      </Tooltip>
                    </Stack.Item>
                  ))}
              </Stack>
            </Section>
          </Section>
        )}
        {current_tab === 'storage' && (
          <Section title="Filtered Reagents" scrollable>
            <ReagentList container={network} height="100%" />
          </Section>
        )}
      </Window.Content>
    </Window>
  );
};
