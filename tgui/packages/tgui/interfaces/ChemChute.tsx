/**
 * @file
 * @copyright 2026 glowbold
 * @author glowbold (https://github.com/pgmzeta)
 * @license ISC
 */

import { BooleanLike } from 'common/react';
import { useState } from 'react';
import { useBackend } from 'tgui/backend';
import {
  Box,
  Button,
  Icon,
  Section,
  Tabs,
  Tooltip,
} from 'tgui-core/components';

import { Window } from '../layouts';
import {
  Reagent,
  ReagentContainer,
  ReagentNetworkList,
  reagentSortMap,
  SortMapId,
} from './common/ReagentInfo';

interface ChemChuteData {
  network: ReagentContainer;
  req_reagents: string[];
  chem_library: Record<string, string>; // static
}

export const ChemChute = () => {
  const { data } = useBackend<ChemChuteData>();
  const { network, req_reagents, chem_library } = data;

  let maxVolume: number = 0;
  network?.contents?.map(
    (reagent: Reagent) => (maxVolume = Math.max(maxVolume, reagent.volume)),
  );

  const [sort, setSort] = useState<SortMapId>(SortMapId.OrderAdded);
  const [showUnavailable, setShowUnavailable] = useState<BooleanLike>(true);
  const [showUnrequested, setShowUnrequested] = useState<BooleanLike>(true);

  return (
    <Window theme="ntos" width={600} height={600} title="Dispensary Chute">
      <Window.Content>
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
          <ReagentNetworkList
            sort={reagentSortMap[sort].compareFunction}
            container={network}
            req_reagents={req_reagents}
            chem_library={chem_library}
            show_unavailable={showUnavailable}
            show_unrequested={showUnrequested}
            verticalAlign="middle"
            renderButtons={(reagent: Reagent) => (
              <Button
                color={req_reagents.includes(reagent.id) ? 'bad' : ''}
                circular
                disabled={!req_reagents.includes(reagent.id)}
                tooltip={req_reagents.includes(reagent.id) && ' Requsted'}
              >
                <Icon
                  name={
                    req_reagents.includes(reagent.id)
                      ? 'comment-medical'
                      : 'comment'
                  }
                  fontWeight={req_reagents.includes(reagent.id) ? 700 : 400}
                />
              </Button>
            )}
            renderButtonsDeps={req_reagents}
          />
        </Section>
      </Window.Content>
    </Window>
  );
};
