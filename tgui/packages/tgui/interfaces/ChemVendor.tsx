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
  Box,
  Button,
  Divider,
  Icon,
  Image,
  NumberInput,
  Section,
  Stack,
  Tabs,
  Tooltip,
} from 'tgui-core/components';

import {
  MethodStateIconMap,
  Reagent,
  ReagentContainer,
  ReagentGraph,
  ReagentList,
} from './common/ReagentInfo';

interface DispenseTypeData {
  icon: string;
  tooltip: string;
}

interface ChemVendorData {
  container: ReagentContainer;
  network: ReagentContainer;
  dispensed_types: Record<string, DispenseTypeData>; // static
  chem_library: Record<string, string>; // static
}

export const ChemicalStorage = () => {};

export const ChemVendor = () => {
  const [current_tab, set_tab] = useState<string>('fill');
  return (
    <Window width={600} height={450} theme="ntos">
      <Window.Content>
        <Stack vertical fill>
          <Stack.Item>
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
          </Stack.Item>
          <Stack.Item grow>
            {current_tab === 'fill' && <FillTab />}
            {current_tab === 'dispense' && <DispenseTab />}
            {current_tab === 'storage' && <StorageTab />}
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};

const FillTab = () => {
  const { data, act } = useBackend<ChemVendorData>();
  const { container } = data;
  const [fill_volume, set_fill_volume] = useSharedState('fill_volume', 25);

  return (
    <Stack vertical fill>
      <Stack.Item>
        <Section
          title={container ? 'Refill ' + container.name : 'Insert Container'}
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
                  unit="u"
                  minValue={1}
                  maxValue={container.maxVolume}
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
      </Stack.Item>
      <Stack.Item grow>
        <AvailableReagents action_name="fill" volume={fill_volume} />
      </Stack.Item>
    </Stack>
  );
};

const DispenseTab = () => {
  const { data } = useBackend<ChemVendorData>();
  const { dispensed_types } = data;

  const [dispense_type, set_dispense_type] = useState('');

  return (
    <Stack vertical fill>
      <Stack.Item>
        <Section title="Product Type" minHeight={11}>
          <Stack vertical>
            <Stack.Item>
              <Stack wrap>
                {Object.keys(dispensed_types).map((k) => (
                  <Stack.Item key={k}>
                    <Button
                      minWidth="185px"
                      onClick={() => set_dispense_type(k)}
                      selected={dispense_type === k}
                      tooltip={dispensed_types[k].tooltip}
                    >
                      <Image
                        src={`data:image/png;base64,${dispensed_types[k].icon}`}
                        style={{
                          verticalAlign: 'middle',
                        }}
                      />
                      {k}
                    </Button>
                  </Stack.Item>
                ))}
              </Stack>
            </Stack.Item>
          </Stack>
        </Section>
      </Stack.Item>
      <Stack.Item grow>
        <AvailableReagents action_name="dispense" vend_type={dispense_type} />
      </Stack.Item>
    </Stack>
  );
};

const StorageTab = () => {
  const { data } = useBackend<ChemVendorData>();
  const { network } = data;

  return (
    <Section title="Chemical Network" fill scrollable>
      <ReagentList container={network} showState fill />
    </Section>
  );
};

interface AvailableReagentsProps {
  action_name: string;
  volume?: number;
  vend_type?: string;
}

const AvailableReagents = (props: AvailableReagentsProps) => {
  const { data, act } = useBackend<ChemVendorData>();
  const { action_name, volume, vend_type } = props;
  const { network, chem_library } = data;

  return (
    <Section title="Dispensible Reagents" scrollable fill>
      <Stack vertical fill>
        <Stack.Item grow>
          <Stack wrap>
            {network &&
              network.contents?.map((reagent: Reagent) => (
                <Stack.Item key={reagent.id}>
                  <Tooltip
                    position="top"
                    content={
                      <Box>
                        {reagent.method ? (
                          <>
                            <b>
                              <span
                                style={{
                                  textTransform: 'capitalize',
                                }}
                              >
                                {reagent.name} -{' '}
                              </span>
                              {
                                MethodStateIconMap[reagent.method].application
                              }{' '}
                            </b>
                            <Divider />
                            {chem_library[reagent.name]}
                          </>
                        ) : (
                          chem_library[reagent.name]
                        )}
                      </Box>
                    }
                  >
                    <Button
                      className="chem-dispenser__dispense-buttons"
                      align="left"
                      minWidth="180px"
                      m={0.1}
                      onClick={() => {
                        act(action_name, {
                          reagent_id: reagent.id,
                          volume: volume,
                          vend_type: vend_type,
                        });
                      }}
                    >
                      <Icon
                        size={1.3}
                        verticalAlign="middle"
                        color={`rgba(${reagent.colorR},${reagent.colorG},${reagent.colorB}, 1)`}
                        name={
                          reagent.method
                            ? MethodStateIconMap[reagent.method].icon
                            : 'circle'
                        }
                        style={{
                          textShadow: '0 0 2px #000',
                        }}
                        pr={
                          reagent.method
                            ? MethodStateIconMap[reagent.method].pr
                            : 0.9
                        }
                      />
                      {reagent.name}
                    </Button>
                  </Tooltip>
                </Stack.Item>
              ))}
          </Stack>
        </Stack.Item>
      </Stack>
    </Section>
  );
};
