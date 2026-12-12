/**
 * @file
 * @copyright 2026
 * @author DisturbHerb (https://github.com/disturbherb/)
 * @license MIT
 */

import { BooleanLike } from 'common/react';
import { useState } from 'react';
import {
  Button,
  LabeledList,
  Section,
  Stack,
  Tooltip,
} from 'tgui-core/components';
import { pluralize } from 'tgui-core/string';

import { useBackend } from '../../backend';
import { Window } from '../../layouts';
import type { TimeControllerData } from './types';

export const TimeController = () => {
  const { act, data } = useBackend<TimeControllerData>();
  const {
    date,
    dateOverride,
    dateOverrideText,
    dateRealTime,
    dateRealTimeText,
    dateText,
    displayYear,
    mirrorRealTime,
    stepSize,
    stepUnit,
    useDisplayYear,
  } = data;

  const [mirrorRealTimeToggle, setMirrorRealTime] = useState(mirrorRealTime);
  const [useDisplayYearToggle, setUseDisplayYear] = useState(useDisplayYear);

  return (
    <Window title="Time Controls" width={400} height={350}>
      <Window.Content>
        <Stack fill vertical>
          <Stack.Item>
            <Section fill>
              <Stack fill vertical textAlign="center">
                <Stack.Item>
                  <Stack fill vertical>
                    <Stack.Item>
                      <Tooltip
                        position="bottom"
                        content="The current time and date according to the actual server."
                      >
                        <h2
                          style={{
                            textDecoration: 'underline dotted',
                            fontSize: 'large',
                          }}
                        >
                          Real Time
                        </h2>
                      </Tooltip>
                    </Stack.Item>
                    <Stack.Item>{dateRealTimeText}</Stack.Item>
                    <Stack.Item>
                      <DateEditor date={dateRealTime} editable={false} />
                    </Stack.Item>
                  </Stack>
                </Stack.Item>
                <Stack.Item>
                  <Stack fill vertical>
                    <Stack.Item>
                      <Tooltip
                        position="bottom"
                        content="The current time and date in the game universe."
                      >
                        <h2
                          style={{
                            textDecoration: 'underline dotted',
                            fontSize: 'large',
                          }}
                        >
                          In-Universe Time
                        </h2>
                      </Tooltip>
                    </Stack.Item>
                    <Stack.Item>{dateText}</Stack.Item>
                    <Stack.Item>
                      <DateEditor
                        date={date}
                        overrideYear={!!useDisplayYear && displayYear}
                      />
                    </Stack.Item>
                  </Stack>
                </Stack.Item>
              </Stack>
            </Section>
          </Stack.Item>
          <Stack.Item grow>
            <Section fill>
              <Stack fill vertical>
                <Stack.Item grow>
                  <LabeledList>
                    <LabeledList.Item
                      label="Mirror Real Time"
                      buttons={
                        <Button.Checkbox
                          checked={mirrorRealTimeToggle}
                          onClick={() =>
                            setMirrorRealTime(!mirrorRealTimeToggle)
                          }
                        />
                      }
                    />
                    <LabeledList.Item
                      label="Use Display Year"
                      buttons={
                        <>
                          <Button.Checkbox
                            checked={useDisplayYearToggle}
                            onClick={() =>
                              setUseDisplayYear(!useDisplayYearToggle)
                            }
                          />
                          {!!useDisplayYearToggle && (
                            <Button>{displayYear}</Button>
                          )}
                        </>
                      }
                    />
                    {!mirrorRealTimeToggle ? (
                      <>
                        <LabeledList.Divider size={1} />
                        <LabeledList.Item
                          label="Step Size"
                          buttons={
                            <>
                              1 real second = <Button>{stepSize}</Button>
                              <Button>
                                {pluralize(stepUnit.toString(), stepSize)}
                              </Button>
                            </>
                          }
                        />
                      </>
                    ) : (
                      ''
                    )}
                  </LabeledList>
                </Stack.Item>
                <Stack.Item>
                  <Stack justify="space-evenly">
                    <Stack.Item>
                      <Button color="good" onClick={() => act('apply')}>
                        Apply Changes
                      </Button>
                    </Stack.Item>
                    <Stack.Item>
                      <Button color="bad" onClick={() => act('revert')}>
                        Revert Changes
                      </Button>
                    </Stack.Item>
                  </Stack>
                </Stack.Item>
              </Stack>
            </Section>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};

interface DateEditorProps {
  date: string;
  editable?: boolean;
  overrideYear?: BooleanLike;
}

const DateEditor = (props: DateEditorProps) => {
  const { act } = useBackend<TimeControllerData>();
  const { date, editable = true, overrideYear } = props;

  const dateObject = new Date(date);

  return (
    <>
      <Button
        color={editable ? (overrideYear ? 'red' : 'default') : 'grey'}
        tooltip="Year"
      >
        {(overrideYear ? overrideYear : dateObject.getFullYear())
          .toString()
          .padStart(4, '0')}
      </Button>
      -
      <Button color={editable ? 'default' : 'grey'} tooltip="Month">
        {dateObject.getMonth().toString().padStart(2, '0')}
      </Button>
      -
      <Button color={editable ? 'default' : 'grey'} tooltip="Day">
        {dateObject.getDay().toString().padStart(2, '0')}
      </Button>
      T
      <Button color={editable ? 'default' : 'grey'} tooltip="Hours">
        {dateObject.getHours().toString().padStart(2, '0')}
      </Button>
      :
      <Button color={editable ? 'default' : 'grey'} tooltip="Minutes">
        {dateObject.getMinutes().toString().padStart(2, '0')}
      </Button>
      :
      <Button color={editable ? 'default' : 'grey'} tooltip="Seconds">
        {dateObject.getSeconds().toString().padStart(2, '0')}
      </Button>
    </>
  );
};
