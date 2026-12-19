import { useBackend } from 'tgui/backend';
import { Section } from 'tgui-core/components';

import { Window } from '../layouts';
import { ReagentContainer, ReagentList } from './common/ReagentInfo';

interface ChemIntakeData {
  network: ReagentContainer;
}

export const ChemIntake = () => {
  const { data } = useBackend<ChemIntakeData>();
  const { network } = data;
  return (
    <Window theme="ntos" width={300} height={450} title="Dispensary Chute">
      <Window.Content>
        <Section title="Chemical Network" fill scrollable>
          <ReagentList container={network} showState fill />
        </Section>
      </Window.Content>
    </Window>
  );
};
