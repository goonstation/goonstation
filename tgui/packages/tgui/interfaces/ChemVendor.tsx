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
  ReagentContainer,
  ReagentGraph,
  ReagentNetworkList,
  reagentSortMap,
  SortMapId,
} from './common/ReagentInfo';
import { SteppedSlider } from './common/SteppedSlider';
import { capitalize } from './common/stringUtils';

interface DispenseTypeData {
  icon: string;
  tooltip: string;
}

interface ChemVendorData {
  container: ReagentContainer;
  network: ReagentContainer;
  req_reagents: string[];
  dispensed_types: Record<string, DispenseTypeData>; // static
  valid_containers: string[];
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
  const { network, container, valid_containers, chem_library } = data;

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
                    !container &&
                    valid_containers.length > 0 && (
                      <Section title="Accepted Items">
                        <Stack vertical>
                          {valid_containers.map((container_name: string) => (
                            <Stack.Item key={container_name}>
                              {capitalize(container_name)}
                            </Stack.Item>
                          ))}
                        </Stack>
                      </Section>
                    )
                  }
                >
                  {!container ? `Insert Container` : `Eject ${container.name}`}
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
                    step={1}
                    onChange={(value) => setFillVolume(value)}
                  />
                )}
              </Stack.Item>
            </Stack>
          }
          minHeight={10}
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
              <Box inline mr={0.7}>
                <Button
                  tooltip="Filter Available Only"
                  color={showUnavailable ? '' : 'bad'}
                  onClick={() => {
                    setShowUnavailable(!showUnavailable);
                  }}
                >
                  <Icon name={showUnavailable ? 'droplet' : 'droplet-slash'} />
                </Button>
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
        <Section title="Select Product Type" minHeight={10}>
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
              <Box inline mr={0.7}>
                <Button
                  tooltip="Filter Available Only"
                  color={showUnavailable ? '' : 'bad'}
                  onClick={() => {
                    setShowUnavailable(!showUnavailable);
                  }}
                >
                  <Icon name={showUnavailable ? 'droplet' : 'droplet-slash'} />
                </Button>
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

  const [sort, setSort] = useState(SortMapId.VolumeDecending);
  const [showUnrequested, setShowUnrequested] = useState<BooleanLike>(true);
  const [showUnavailable, setShowUnavailable] = useState<BooleanLike>(true);

  return (
    <Section
      title="Chemical Network"
      fill
      buttons={
        <Box>
          <Box inline mr={0.7}>
            <Button
              tooltip="Filter Available Only"
              color={showUnavailable ? '' : 'bad'}
              onClick={() => {
                setShowUnavailable(!showUnavailable);
              }}
            >
              <Icon name={showUnavailable ? 'droplet' : 'droplet-slash'} />
            </Button>
            <Button
              tooltip="Filter Requested Only"
              color={showUnrequested ? '' : 'bad'}
              onClick={() => {
                setShowUnrequested(!showUnrequested);
              }}
            >
              <Icon
                name={showUnrequested ? 'comment' : 'comment-medical'}
                fontWeight={showUnrequested ? 400 : 700}
              />
            </Button>
          </Box>
          <Box inline>
            <Tabs>
              {reagentSortMap.map((sortBy) => (
                <Tooltip content={sortBy.tooltip} key={sortBy.id}>
                  <Tabs.Tab
                    key={sortBy.id}
                    textAlign="center"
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
      <ReagentNetworkList
        sort={reagentSortMap[sort].compareFunction}
        container={network}
        chem_library={chem_library}
        req_reagents={req_reagents}
        show_unrequested={showUnrequested}
        show_unavailable={showUnavailable}
        renderButtons={(reagent: Reagent) => (
          <Button
            width={7}
            color={req_reagents.includes(reagent.id) ? 'bad' : ''}
            disabled={req_reagents.includes(reagent.id)}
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
            {req_reagents.includes(reagent.id) && ' On File'}
            {!req_reagents.includes(reagent.id) && ' Request'}
          </Button>
        )}
        renderButtonsDeps={req_reagents}
      />
    </Section>
  );
};
