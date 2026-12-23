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
  Icon,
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
import { SteppedSlider } from './common/SteppedSlider';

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
  const { data } = useBackend<ChemVendorData>();
  const { container } = data;
  const [currentTab, setCurrentTab] = useState<string>(
    container ? 'fill' : 'dispense',
  );
  return (
    <Window width={600} height={600} theme="ntos">
      <Window.Content>
        <Stack vertical fill>
          <Stack.Item>
            <Tabs fluid align="center" fontSize={1.4} fontWeight="bold">
              <Tabs.Tab
                selected={currentTab === 'fill'}
                onClick={() => {
                  setCurrentTab('fill');
                }}
              >
                Refill Container
              </Tabs.Tab>
              <Tabs.Tab
                selected={currentTab === 'dispense'}
                onClick={() => {
                  setCurrentTab('dispense');
                }}
              >
                Dispense Consumable
              </Tabs.Tab>
              <Tabs.Tab
                selected={currentTab === 'storage'}
                onClick={() => {
                  setCurrentTab('storage');
                }}
              >
                Network Storage
              </Tabs.Tab>
            </Tabs>
          </Stack.Item>
          <Stack.Item grow>
            {currentTab === 'fill' && <FillTab />}
            {currentTab === 'dispense' && <DispenseTab />}
            {currentTab === 'storage' && <StorageTab />}
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};

const FillTab = () => {
  const { data, act } = useBackend<ChemVendorData>();
  const { network, container, chem_library } = data;

  const [showUnavailable, setShowUnavailable] = useState<BooleanLike>(true);
  const [sort, setSort] = useState<SortMapId>(SortMapId.VolumeDecending);

  const [fillVolume, setFillVolume] = useState<number>(10);

  const doFill = (reagent_id: string) => {
    act('fill', { reagent_id: reagent_id, volume: fillVolume });
  };

  return (
    <Stack vertical fill>
      <Stack.Item>
        <Section
          title={
            <Stack>
              <Stack.Item>
                <Button
                  icon="eject"
                  onClick={() => act('eject')}
                  tooltip={
                    !container && (
                      <Section title="Accepted Items">
                        <Stack vertical>
                          <Stack.Item>Auto-Menders</Stack.Item>
                          <Stack.Item>Refill Cartridges</Stack.Item>
                          <Stack.Item>Hyposprays</Stack.Item>
                          <Stack.Item>Syringes</Stack.Item>
                          <Stack.Item>Glass Bottles</Stack.Item>
                          <Stack.Item>Glass Beakers</Stack.Item>
                          <Stack.Item>Auto-Injector Fillers</Stack.Item>
                        </Stack>
                      </Section>
                    )
                  }
                >
                  {!container
                    ? `Insert Container`
                    : `Eject ${container.name} (${container.totalVolume}/${container.maxVolume})`}
                </Button>
              </Stack.Item>
              <Stack.Item grow>
                {container && (
                  <SteppedSlider
                    format={toFixed}
                    value={fillVolume}
                    minValue={1}
                    maxValue={container ? container.maxVolume : 1}
                    stepAmount={5}
                    nudgeAmount={1}
                    step={1}
                    onChange={(value) => setFillVolume(value)}
                  />
                )}
              </Stack.Item>
            </Stack>
          }
          minHeight={11}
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
                  icon="droplet-slash"
                  onClick={() => {
                    setShowUnavailable(!showUnavailable);
                  }}
                />
              </Box>
              <Box inline>
                <Tabs align="center">
                  {reagentSortMap.map((sortBy) => (
                    <Tooltip content={sortBy.tooltip} key={sortBy.id}>
                      <Tabs.Tab
                        width="100%"
                        selected={sort === sortBy.id}
                        onClick={() => setSort(sortBy.id)}
                      >
                        <Icon name={sortBy.icon} />
                      </Tabs.Tab>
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
                onReagentClick={doFill}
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

  const [showUnavailable, setShowUnavailable] = useState<BooleanLike>(true);
  const [sort, setSort] = useState(SortMapId.VolumeDecending);

  const [dispenseType, setDispenseType] = useState(
    Object.keys(dispensed_types)[0],
  );

  const doDispense = (reagent_id: string) => {
    act('dispense', { reagent_id: reagent_id, vend_type: dispenseType });
  };

  return (
    <Stack vertical fill>
      <Stack.Item>
        <Section title="Select Product Type" minHeight={11} buttons>
          <Stack vertical fill>
            <Stack.Item>
              <Stack wrap>
                {Object.keys(dispensed_types).map((k) => (
                  <Stack.Item key={k}>
                    <Button
                      minWidth="180px"
                      onClick={() => setDispenseType(k)}
                      selected={dispenseType === k}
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
                  icon="droplet-slash"
                  onClick={() => {
                    setShowUnavailable(!showUnavailable);
                  }}
                />
              </Box>
              <Box inline>
                <Tabs align="center">
                  {reagentSortMap.map((sortBy) => (
                    <Tooltip content={sortBy.tooltip} key={sortBy.id}>
                      <Tabs.Tab
                        selected={sort === sortBy.id}
                        onClick={() => setSort(sortBy.id)}
                      >
                        <Icon name={sortBy.icon} />
                      </Tabs.Tab>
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
                onReagentClick={doDispense}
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
              icon="droplet-slash"
              onClick={() => {
                setShowUnavailable(!showUnavailable);
              }}
            />
          </Box>
          <Box inline>
            <Tabs>
              {reagentSortMap.map((sortBy) => (
                <Tabs.Tab
                  key={sortBy.id}
                  textAlign="center"
                  selected={sort === sortBy.id}
                  onClick={() => setSort(sortBy.id)}
                >
                  <Icon name={sortBy.icon} />
                </Tabs.Tab>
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
            width={7}
            color={req_reagents.includes(reagent.id) ? 'bad' : ''}
            circular
            onClick={() => {
              act('request', {
                reagent_id: reagent.id,
              });
            }}
          >
            <Icon
              name={
                req_reagents.includes(reagent.id)
                  ? 'comment-medical'
                  : 'comment'
              }
              fontWeight={req_reagents.includes(reagent.id) ? 700 : 400}
            />
            {req_reagents.includes(reagent.id) && ' Cancel'}
            {!req_reagents.includes(reagent.id) && ' Request'}
          </Button>
        )}
        renderButtonsDeps={req_reagents}
      />
    </Section>
  );
};
