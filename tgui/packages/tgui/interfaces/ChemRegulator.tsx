/**
 * @file
 * @copyright 2026 glowbold
 * @author glowbold (https://github.com/pgmzeta)
 * @license ISC
 */

import { BooleanLike } from 'common/react';
import { useBackend } from 'tgui/backend';
import {
  AnimatedNumber,
  Box,
  Button,
  Icon,
  Knob,
  Section,
  Stack,
} from 'tgui-core/components';
import { classes } from 'tgui-core/react';

import { Window } from '../layouts';
import {
  getTemperatureChangeName,
  getTemperatureColor,
  getTemperatureIcon,
} from './common/temperatureUtils';

interface ChemRegulatorData {
  active: BooleanLike;
  current: number;
  target: number;
  minumum: number;
  maximum: number;
}

export const ChemRegulator = () => {
  const { data, act } = useBackend<ChemRegulatorData>();
  const { active, current, target, minumum, maximum } = data;

  return (
    <Window theme="ntos" width={400} height={250} title="Fluid Regulator">
      <Window.Content>
        <Section title="Temperature Control">
          <Stack align="center">
            <Stack.Item>
              <Knob
                animated
                size={2}
                value={target}
                minValue={minumum}
                maxValue={maximum}
                format={(value) => value + ' K'}
                onChange={(e, value) =>
                  act('setTemperature', { temperature: value })
                }
              />
            </Stack.Item>
            <Stack.Item grow basis={0} overflow="hidden">
              <Box
                className="ChemHeater__TemperatureNumber"
                nowrap
                p={1}
                fontSize={1.5}
                color={getTemperatureColor(target)}
                backgroundColor="black"
              >
                <Box fontSize={1}>Target</Box>
                <Icon name={getTemperatureIcon(target)} pr={0.5} />
                <AnimatedNumber value={target} /> K
              </Box>
            </Stack.Item>
            <Stack.Item basis={9.6} align="center">
              <Button
                icon="power-off"
                disabled={!current}
                color={active ? 'green' : 'red'}
                fluid
                height="100%"
                fontSize={1.25}
                textAlign="center"
                onClick={() => act('toggle')}
              >
                {active ? 'Activated' : 'Deactivated'}
              </Button>
            </Stack.Item>
          </Stack>
        </Section>
        <Section title="Network Temperature">
          <Box
            className={classes([
              'ChemHeater__TemperatureBox',
              active &&
                `ChemHeater__TemperatureBox__${getTemperatureChangeName(current, target)}`,
            ])}
          >
            {
              <Box
                fontSize={2}
                color={getTemperatureColor(current)}
                className={'ChemHeater__TemperatureNumber'}
              >
                <Icon
                  name="long-arrow-alt-down"
                  className={classes([
                    'ChemHeater__TemperatureArrow',
                    active &&
                      `ChemHeater__TemperatureArrow__${getTemperatureChangeName(current, target)}`,
                  ])}
                  pt="2px"
                  pr={0.25}
                  style={{
                    transform: active
                      ? `scaleY(${Math.sign(current - target)})`
                      : 'scaleY(0)',
                  }}
                />
                <Icon name={getTemperatureIcon(current)} pr={0.5} />
                <AnimatedNumber value={current} /> K
              </Box>
            }
          </Box>
        </Section>
      </Window.Content>
    </Window>
  );
};
