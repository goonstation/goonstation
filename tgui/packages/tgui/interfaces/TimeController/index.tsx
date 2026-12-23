/**
 * @file
 * @copyright 2026
 * @author DisturbHerb (https://github.com/disturbherb/)
 * @license MIT
 */

import { BooleanLike } from 'common/react';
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
import type { DateProps, TimeControllerData } from './types';

export const TimeController = () => {
  return (
    <Window title="Time Controls" width={400} height={400}>
      <Window.Content>
        <Stack fill vertical>
          <Stack.Item>
            <TimeDisplays />
          </Stack.Item>
          <Stack.Item grow>
            <ParamEditor />
          </Stack.Item>
          <Stack.Item>
            <ConfirmButtons />
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};

const TimeDisplays = () => {
  const { data } = useBackend<TimeControllerData>();
  const { dateRealWorldText, dateRealWorld, dateText, date, useRealWorldTime } =
    data;
  return (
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
            <Stack.Item>{dateRealWorldText}</Stack.Item>
            <Stack.Item>
              <DateEditor date={dateRealWorld} editable={false} />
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
                date={useRealWorldTime ? dateRealWorld : date}
                editable={!useRealWorldTime}
                inUniverse
              />
            </Stack.Item>
          </Stack>
        </Stack.Item>
      </Stack>
    </Section>
  );
};

interface DateEditorProps {
  date: DateProps;
  editable?: BooleanLike;
  inUniverse?: boolean;
}

const DateEditor = (props: DateEditorProps) => {
  const { act, data } = useBackend<TimeControllerData>();
  const { currentlyEditing, displayYear, useDisplayYear } = data;
  const { date, editable = true, inUniverse = false } = props;

  return (
    <>
      <Button
        color={
          inUniverse && useDisplayYear
            ? 'red'
            : editable
              ? currentlyEditing
                ? 'good'
                : 'default'
              : 'grey'
        }
        tooltip="Year"
        onClick={() =>
          editable &&
          !useDisplayYear &&
          act('override_time', { elem: 'year', value: date.year })
        }
      >
        {inUniverse && useDisplayYear
          ? displayYear.toString().padStart(4, '0')
          : date.year}
      </Button>
      -
      <Button
        color={editable ? (currentlyEditing ? 'good' : 'default') : 'grey'}
        tooltip="Month"
        onClick={() =>
          editable && act('override_time', { elem: 'month', value: date.month })
        }
      >
        {date.month}
      </Button>
      -
      <Button
        color={editable ? (currentlyEditing ? 'good' : 'default') : 'grey'}
        tooltip="Day"
        onClick={() =>
          editable && act('override_time', { elem: 'day', value: date.day })
        }
      >
        {date.day}
      </Button>
      T
      <Button
        color={editable ? (currentlyEditing ? 'good' : 'default') : 'grey'}
        tooltip="Hours"
        onClick={() =>
          editable && act('override_time', { elem: 'hours', value: date.hours })
        }
      >
        {date.hours}
      </Button>
      :
      <Button
        color={editable ? (currentlyEditing ? 'good' : 'default') : 'grey'}
        tooltip="Minutes"
        onClick={() =>
          editable &&
          act('override_time', { elem: 'minutes', value: date.minutes })
        }
      >
        {date.minutes}
      </Button>
      :
      <Button
        color={editable ? (currentlyEditing ? 'good' : 'default') : 'grey'}
        tooltip="Seconds"
        onClick={() =>
          editable &&
          act('override_time', { elem: 'seconds', value: date.seconds })
        }
      >
        {date.seconds}
      </Button>
      <Button
        color={editable ? (currentlyEditing ? 'good' : 'default') : 'grey'}
        tooltip="Timezone"
        onClick={() =>
          editable &&
          act('override_time', { elem: 'timezone', value: date.timezone })
        }
      >
        {date.timezone}
      </Button>
    </>
  );
};

const ParamEditor = () => {
  const { act, data } = useBackend<TimeControllerData>();
  const { useRealWorldTime, useDisplayYear, displayYear, stepSize, stepUnit } =
    data;

  return (
    <Section fill>
      <Stack fill vertical>
        <Stack.Item grow>
          <LabeledList>
            <LabeledList.Item
              label="Mirror Real Time"
              buttons={
                <Button.Checkbox
                  checked={useRealWorldTime}
                  onClick={() => act('override_use_real_world_time')}
                />
              }
            />
            <LabeledList.Item
              label="Use Display Year"
              buttons={
                <>
                  <Button.Checkbox
                    checked={useDisplayYear}
                    onClick={() => act('override_use_display_year')}
                  />
                  {!!useDisplayYear && (
                    <Button onClick={() => act('override_display_year')}>
                      {displayYear}
                    </Button>
                  )}
                </>
              }
            />
            {!useRealWorldTime ? (
              <>
                <LabeledList.Divider size={1} />
                <LabeledList.Item
                  label="Step Size"
                  buttons={
                    <>
                      1 real second ={' '}
                      <Button onClick={() => act('override_step_size')}>
                        {stepSize}
                      </Button>
                      <Button onClick={() => act('override_step_units')}>
                        {pluralize(stepUnit, stepSize)}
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
      </Stack>
    </Section>
  );
};

const ConfirmButtons = () => {
  const { act, data } = useBackend<TimeControllerData>();
  const { currentlyEditing } = data;

  return (
    <Section>
      <Stack justify="space-evenly">
        <Stack.Item>
          <Button
            color={currentlyEditing ? 'good' : 'grey'}
            onClick={() => !!currentlyEditing && act('apply')}
          >
            Apply Changes
          </Button>
        </Stack.Item>
        <Stack.Item>
          <Button
            color={currentlyEditing ? 'bad' : 'grey'}
            onClick={() => !!currentlyEditing && act('revert')}
          >
            Revert Changes
          </Button>
        </Stack.Item>
      </Stack>
    </Section>
  );
};
