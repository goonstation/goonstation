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
  ReagentBar,
  ReagentContainer,
  reagentSortMap,
  ReagentStorageList,
  SortMapId,
} from './common/ReagentInfo';
import { Led } from './DiskRack/LED';

interface ChemIntakeData {
  network: ReagentContainer;
  req_reagents: string[];
  chem_library: Record<string, string>; // static
}

export const ChemIntake = () => {
  const { data } = useBackend<ChemIntakeData>();
  const { network, req_reagents, chem_library } = data;

  let maxVolume: number = 0;
  network?.contents?.map(
    (reagent: Reagent) => (maxVolume = Math.max(maxVolume, reagent.volume)),
  );

  const [sort, setSort] = useState<SortMapId>(SortMapId.VolumeDecending);
  const [showUnavailable, setShowUnavailable] = useState<BooleanLike>(true);

  return (
    <Window theme="ntos" width={600} height={600} title="Dispensary Chute">
      <Window.Content>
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
          <ReagentBar minWidth={20} container={network} />
          <ReagentStorageList
            sort={reagentSortMap[sort].compareFunction}
            container={network}
            chem_library={chem_library}
            show_unavailable={showUnavailable}
            verticalAlign="middle"
            renderButtons={(reagent: Reagent) => (
              <Box height={2} mt={0.2}>
                <Tooltip
                  content={req_reagents.includes(reagent.id) ? 'Requested' : ''}
                >
                  <Box>
                    <Led
                      flashing={req_reagents.includes(reagent.id)}
                      litColor="#09f"
                      unlitColor="#036"
                    />
                  </Box>
                </Tooltip>
              </Box>
            )}
            renderButtonsDeps={req_reagents}
          />
        </Section>
      </Window.Content>
    </Window>
  );
};
