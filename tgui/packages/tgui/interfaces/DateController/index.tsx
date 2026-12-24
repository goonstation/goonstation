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
import { classes } from 'tgui-core/react';
import { pluralize } from 'tgui-core/string';

import { useBackend } from '../../backend';
import { Window } from '../../layouts';
import type { DateControllerData, DateProps } from './types';

export const DateController = () => {
  return (
    <Window title="Date Controls" width={400} height={400}>
      <Window.Content>
        <Stack fill vertical>
          <Stack.Item>
            <DateDisplays />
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

const DateDisplays = () => {
  const { data } = useBackend<DateControllerData>();
  const { dateRealWorldText, dateRealWorld, dateText, date, useRealWorldDate } =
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
                <span
                  className={classes([
                    'DateController__header',
                    'DateController__tooltip',
                  ])}
                >
                  Real Date
                </span>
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
                <span
                  className={classes([
                    'DateController__header',
                    'DateController__tooltip',
                  ])}
                >
                  In-Universe Date
                </span>
              </Tooltip>
            </Stack.Item>
            <Stack.Item>
              {useRealWorldDate ? dateRealWorldText : dateText}
            </Stack.Item>
            <Stack.Item>
              <DateEditor
                date={useRealWorldDate ? dateRealWorld : date}
                editable={!useRealWorldDate}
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
  const { act, data } = useBackend<DateControllerData>();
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
          act('override_date', { elem: 'year', value: date.year })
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
          editable && act('override_date', { elem: 'month', value: date.month })
        }
      >
        {date.month}
      </Button>
      -
      <Button
        color={editable ? (currentlyEditing ? 'good' : 'default') : 'grey'}
        tooltip="Day"
        onClick={() =>
          editable && act('override_date', { elem: 'day', value: date.day })
        }
      >
        {date.day}
      </Button>
      T
      <Button
        color={editable ? (currentlyEditing ? 'good' : 'default') : 'grey'}
        tooltip="Hours"
        onClick={() =>
          editable && act('override_date', { elem: 'hours', value: date.hours })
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
          act('override_date', { elem: 'minutes', value: date.minutes })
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
          act('override_date', { elem: 'seconds', value: date.seconds })
        }
      >
        {date.seconds}
      </Button>
      <Button
        color={editable ? (currentlyEditing ? 'good' : 'default') : 'grey'}
        tooltip="Timezone"
        onClick={() =>
          editable &&
          act('override_date', { elem: 'timezone', value: date.timezone })
        }
      >
        {date.timezone}
      </Button>
    </>
  );
};

const ParamEditor = () => {
  const { act, data } = useBackend<DateControllerData>();
  const {
    currentlyEditing,
    displayYear,
    stepSize,
    stepUnit,
    useDisplayYear,
    useRealWorldDate,
  } = data;

  return (
    <Section fill>
      <Stack fill vertical>
        <Stack.Item grow>
          <LabeledList>
            <LabeledList.Item
              label={
                <Tooltip
                  position="bottom"
                  content="If active, In-Universe Date will match the server's Real Date."
                >
                  <span className="DateController__tooltip">
                    Mirror Real Date:
                  </span>
                </Tooltip>
              }
              buttons={
                <Button.Checkbox
                  checked={useRealWorldDate}
                  onClick={() => act('override_use_real_world_date')}
                />
              }
            />
            <LabeledList.Item
              label={
                <Tooltip
                  position="bottom"
                  content="If active, display a different year to the actual In-Universe Date's year. Datetime calculations will still use the actual year."
                >
                  <span className="DateController__tooltip">
                    Use Display Year:
                  </span>
                </Tooltip>
              }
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
            {!useRealWorldDate ? (
              <>
                <LabeledList.Divider size={1} />
                <LabeledList.Item
                  label={
                    <Tooltip
                      position="bottom"
                      content="How many units of time should pass each Real World second?"
                    >
                      <span className="DateController__tooltip">
                        Step Size:
                      </span>
                    </Tooltip>
                  }
                  buttons={
                    <>
                      1 real second ={' '}
                      <Button
                        color={currentlyEditing ? 'good' : 'default'}
                        onClick={() => act('override_step_size')}
                      >
                        {stepSize}
                      </Button>
                      <Button
                        color={currentlyEditing ? 'good' : 'default'}
                        onClick={() => act('override_step_units')}
                      >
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
  const { act, data } = useBackend<DateControllerData>();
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
