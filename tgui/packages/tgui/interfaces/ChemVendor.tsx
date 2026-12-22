/**
 * @file
 * @copyright 2026 glowbold
 * @author glowbold (https://github.com/pgmzeta)
 * @license ISC
 */

import { toFixed } from 'common/math';
import { BooleanLike } from 'common/react';
import React, { useState } from 'react';
import { useBackend } from 'tgui/backend';
import { Window } from 'tgui/layouts';
import {
  Box,
  Button,
  Image,
  Section,
  Stack,
  Tabs,
  Tooltip,
} from 'tgui-core/components';

import {
  AvailableReagents,
  Reagent,
  ReagentBar,
  ReagentContainer,
  ReagentGraph,
  reagentSortMap,
  ReagentStorageList,
  SortMapId,
} from './common/ReagentInfo';
import { SteppedSlider } from './TeleConsole/SteppedSlider';

interface DispenseTypeData {
  icon: string;
  tooltip: string;
}

interface ChemVendorData {
  container: ReagentContainer;
  network: ReagentContainer;
  req_reagents: string[];
  dispensed_types: Record<string, DispenseTypeData>; // static
  chem_library: Record<string, string>; // static
}

export const ChemicalStorage = () => {};

export const ChemVendor = () => {
  const [current_tab, set_tab] = useState<string>('dispense');
  return (
    <Window width={600} height={600} theme="ntos">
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
  const { network, container, chem_library } = data;
  const [fill_volume, set_fill_volume] = useState<number>(10);
  const [sort, setSort] = useState<SortMapId>(SortMapId.VolumeDecending);
  const [chosen_reagent_id, set_chosen_reagent_id] = useState<string>(
    network?.contents?.sort(reagentSortMap[sort].compareFunction)[0].id ?? '',
  );

  const [showUnavailable, setShowUnavailable] = useState<BooleanLike>(true);
  return (
    <Stack vertical fill>
      <Stack.Item>
        <Section
          title={container ? 'Refill ' + container.name : 'Insert Container'}
          minHeight={11}
          buttons={
            <Stack>
              <Stack.Item grow>
                <SteppedSlider
                  format={toFixed}
                  value={fill_volume}
                  minValue={1}
                  maxValue={container ? container.maxVolume : 1}
                  step={1}
                  onChange={(value) => set_fill_volume(value)}
                />
              </Stack.Item>
              <Stack.Item>
                <Button
                  color="green"
                  icon="fill-drip"
                  onClick={() =>
                    act('fill', {
                      reagent_id: chosen_reagent_id,
                      volume: fill_volume,
                    })
                  }
                  disabled={!container}
                >
                  Fill
                </Button>
              </Stack.Item>
              <Stack.Item>
                <Button
                  color="green"
                  icon="eject"
                  onClick={() => act('eject')}
                  disabled={!container}
                >
                  Eject
                </Button>
              </Stack.Item>
            </Stack>
          }
        >
          {!!container && (
            <Stack vertical>
              <Stack.Item />
              <Stack.Item>
                <ReagentGraph container={container} />
              </Stack.Item>
            </Stack>
          )}
        </Section>
      </Stack.Item>
      <Stack.Item grow>
        <Section
          title="Select Reagent"
          fill
          scrollable
          buttons={
            <Box>
              <Box inline pr={4}>
                <Button
                  tooltip="Show Unavailable"
                  selected={showUnavailable}
                  icon={showUnavailable ? 'square-check' : 'square'}
                  onClick={() => {
                    setShowUnavailable(!showUnavailable);
                  }}
                />
              </Box>
              <Box inline>
                <Tabs textAlign="center">
                  {reagentSortMap.map((sortBy) => (
                    <Tooltip content={sortBy.tooltip} key={sortBy.id}>
                      <Tabs.Tab
                        selected={sort === sortBy.id}
                        onClick={() => setSort(sortBy.id)}
                        icon={sortBy.icon}
                      />
                    </Tooltip>
                  ))}
                </Tabs>
              </Box>
            </Box>
          }
        >
          <Stack vertical fill scrollable>
            <Stack.Item />
            <Stack.Item grow>
              <AvailableReagents
                sort={reagentSortMap[sort].compareFunction}
                container={network}
                reagent_setter={set_chosen_reagent_id}
                chosen_reagent={chosen_reagent_id}
                chem_library={chem_library}
                show_unavailable={showUnavailable}
              />
            </Stack.Item>
          </Stack>
        </Section>
      </Stack.Item>
    </Stack>
  );
};

const DispenseTab = () => {
  const { data, act } = useBackend<ChemVendorData>();
  const { network, dispensed_types, chem_library } = data;

  const [dispense_type, set_dispense_type] = useState(
    Object.keys(dispensed_types)[0],
  );

  const [sort, setSort] = useState(SortMapId.VolumeDecending);
  const [showUnavailable, setShowUnavailable] = useState<BooleanLike>(true);

  const [chosen_reagent_id, set_chosen_reagent_id] = useState<string>(
    network?.contents?.sort(reagentSortMap[sort].compareFunction)[0].id ?? '',
  );

  return (
    <Stack vertical fill>
      <Stack.Item>
        <Section
          title="Select Product Type"
          minHeight={11}
          buttons={
            <Button
              selected
              icon="pump-medical"
              onClick={() => {
                act('dispense', {
                  reagent_id: chosen_reagent_id,
                  vend_type: dispense_type,
                });
              }}
              fontSize={1.1}
            >
              <Box inline bold>
                Dispense
              </Box>
            </Button>
          }
        >
          <Stack vertical fill>
            <Stack.Item>
              <Stack wrap>
                {Object.keys(dispensed_types).map((k) => (
                  <Stack.Item key={k}>
                    <Button
                      minWidth="180px"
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
        <Section
          title="Select Reagent"
          fill
          scrollable
          buttons={
            <Box>
              <Box inline pr={4}>
                <Button
                  tooltip="Show Unavailable"
                  selected={showUnavailable}
                  icon={showUnavailable ? 'square-check' : 'square'}
                  onClick={() => {
                    setShowUnavailable(!showUnavailable);
                  }}
                />
              </Box>
              <Box inline>
                <Tabs textAlign="center">
                  {reagentSortMap.map((sortBy) => (
                    <Tooltip content={sortBy.tooltip} key={sortBy.id}>
                      <Tabs.Tab
                        selected={sort === sortBy.id}
                        onClick={() => setSort(sortBy.id)}
                        icon={sortBy.icon}
                      />
                    </Tooltip>
                  ))}
                </Tabs>
              </Box>
            </Box>
          }
        >
          <Stack vertical fill scrollable>
            <Stack.Item />
            <Stack.Item grow>
              <AvailableReagents
                sort={reagentSortMap[sort].compareFunction}
                container={network}
                reagent_setter={set_chosen_reagent_id}
                chosen_reagent={chosen_reagent_id}
                chem_library={chem_library}
                show_unavailable={showUnavailable}
              />
            </Stack.Item>
          </Stack>
        </Section>
      </Stack.Item>
    </Stack>
  );
};

const StorageTab = () => {
  const { data, act } = useBackend<ChemVendorData>();
  const { network, req_reagents, chem_library } = data;

  let maxVolume: number = 0;
  network.contents?.map(
    (reagent: Reagent) => (maxVolume = Math.max(maxVolume, reagent.volume)),
  );

  const [sort, setSort] = useState(SortMapId.VolumeDecending);
  const [showUnavailable, setShowUnavailable] = useState<BooleanLike>(true);

  return (
    <Section
      title="Chemical Network"
      fill
      buttons={
        <Box>
          <Box inline pr={4}>
            <Button
              tooltip="Show Unavailable"
              selected={showUnavailable}
              icon={showUnavailable ? 'square-check' : 'square'}
              onClick={() => {
                setShowUnavailable(!showUnavailable);
              }}
            />
          </Box>
          <Box inline>
            <Tabs textAlign="center">
              {reagentSortMap.map((sortBy) => (
                <Tooltip content={sortBy.tooltip} key={sortBy.id}>
                  <Tabs.Tab
                    selected={sort === sortBy.id}
                    onClick={() => setSort(sortBy.id)}
                    icon={sortBy.icon}
                  />
                </Tooltip>
              ))}
            </Tabs>
          </Box>
        </Box>
      }
    >
      <ReagentBar minWidth={20} container={network} />
      <ReagentStorageList
        sort={reagentSortMap[sort].compareFunction}
        container={network}
        chem_library={chem_library}
        show_unavailable={showUnavailable}
        renderButtons={(reagent: Reagent) => (
          <Button
            icon={
              req_reagents.includes(reagent.id) ? 'comment-medical' : 'comment'
            }
            align="center"
            width={7}
            color={req_reagents.includes(reagent.id) ? 'bad' : ''}
            onClick={() => {
              act('request', {
                reagent_id: reagent.id,
              });
            }}
          >
            {req_reagents.includes(reagent.id) ? 'Cancel' : 'Request'}
          </Button>
        )}
        renderButtonsDeps={req_reagents}
      />
    </Section>
  );
};
