/**
 * @file
 * @copyright 2026
 * @author DisturbHerb (https://github.com/disturbherb/)
 * @license MIT
 */

import { useBackend } from '../../backend';
import {
  Button,
  LabeledList,
  Section,
  Stack,
  Tooltip,
} from 'tgui-core/components';
import { Window } from '../../layouts';
import { pluralize } from 'tgui-core/string';
import type { TimeControllerData } from './types';
import { BooleanLike } from 'common/react';

export const TimeController = () => {
  const { act, data } = useBackend<TimeControllerData>();
  const {
    date,
    mirrorRealTime,
    useDisplayYear,
    displayYear,
    stepSize,
    stepUnit,
  } = data;

  const realTime = new Date(date);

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
                    <Stack.Item>
                      <DateAsText date={realTime} />
                    </Stack.Item>
                    <Stack.Item>
                      <DateEditor date={realTime} editable={false} />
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
                    <Stack.Item>
                      <DateAsText date={realTime} />
                    </Stack.Item>
                    <Stack.Item>
                      <DateEditor
                        date={realTime}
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
                      buttons={<Button.Checkbox checked={mirrorRealTime} />}
                    />
                    <LabeledList.Item
                      label="Use Display Year"
                      buttons={
                        <>
                          <Button.Checkbox checked={useDisplayYear} />
                          {!!useDisplayYear && <Button>{displayYear}</Button>}
                        </>
                      }
                    />
                    {!mirrorRealTime ? (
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
                      <Button color="good">Apply Changes</Button>
                    </Stack.Item>
                    <Stack.Item>
                      <Button color="bad">Revert Changes</Button>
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

interface DateAsTextProps {
  date: Date;
}

const DateAsText = (props: DateAsTextProps) => {
  const { date } = props;
  return Intl.DateTimeFormat('en-US', {
    dateStyle: 'full',
    timeStyle: 'long',
  }).format(date);
};

interface DateEditorProps {
  date: Date;
  editable?: Boolean;
  overrideYear?: BooleanLike;
}

const DateEditor = (props: DateEditorProps) => {
  const { act, data } = useBackend<TimeControllerData>();
  const { date, editable = true, overrideYear } = props;

  return (
    <>
      <Button color={editable ? (overrideYear ? 'red' : 'default') : 'grey'}>
        {(overrideYear ? overrideYear : date.getFullYear())
          .toString()
          .padStart(4, '0')}
      </Button>
      -
      <Button color={editable ? 'default' : 'grey'}>
        {date.getMonth().toString().padStart(2, '0')}
      </Button>
      -
      <Button color={editable ? 'default' : 'grey'}>
        {date.getDay().toString().padStart(2, '0')}
      </Button>
      T
      <Button color={editable ? 'default' : 'grey'}>
        {date.getHours().toString().padStart(2, '0')}
      </Button>
      :
      <Button color={editable ? 'default' : 'grey'}>
        {date.getMinutes().toString().padStart(2, '0')}
      </Button>
      :
      <Button color={editable ? 'default' : 'grey'}>
        {date.getSeconds().toString().padStart(2, '0')}
      </Button>
    </>
  );
};
