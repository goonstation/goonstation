/**
 * @file
 * @copyright 2026
 * @author Mr. Moriarty (https://github.com/Mister-Moriarty)
 * @license MIT
 */

import { round } from 'common/math';
import { useState } from 'react';
import { Box, Button, Stack, Table, Tooltip } from 'tgui-core/components';

import { PieChartProps, PieChartSectorProps } from './type';

export const PieChart = (props: PieChartProps) => {
  const sectorEntries = Object.entries(props.sectors);
  const [displayedIndices, setDisplayedIndices] = useState(
    sectorEntries.map(() => true),
  );

  const toggleSector = (i: number) => {
    setDisplayedIndices((indices) => {
      indices[i] = !indices[i];
      return indices;
    });
  };

  const brewerDark2 = [
    '#1b9e77',
    '#d95f02',
    '#7570b3',
    '#e7298a',
    '#66a61e',
    '#e6ab02',
    '#a6761d',
    '#666666',
  ];
  const numColours = brewerDark2.length;

  const total = sectorEntries
    .filter((record, index) => displayedIndices[index])
    .reduce((n, [key, value]) => n + value, 0);

  const scaling: number = total ? 100 / total : 0;

  let offset = 0;
  const sectors: PieChartSectorProps[] = sectorEntries.map(
    ([key, value], index) => {
      const portion = value * scaling;
      const start = offset;

      const enabled = displayedIndices[index] && portion !== 0;
      if (enabled) {
        offset += portion;
      }

      return {
        name: key,
        value: value,
        portion: portion,
        colour: brewerDark2[index % numColours],
        diameter: props.diameter,
        enabled: enabled,
        offset: start,
      };
    },
  );

  const enabledSectors = sectors.filter((sector) => sector.enabled);

  return (
    <Stack>
      <Stack.Item mx={5}>
        <svg
          className="PieChart"
          width={props.diameter}
          height={props.diameter}
        >
          {enabledSectors.length ? (
            enabledSectors.map((sector, index) => (
              <PieChartSector key={index} {...sector} />
            ))
          ) : (
            <circle
              fill="var(--color-primary)"
              opacity={0.3}
              cx={props.diameter / 2}
              cy={props.diameter / 2}
              r={props.diameter / 2}
            />
          )}
        </svg>
      </Stack.Item>
      <Stack.Item>
        <Table>
          {sectors.map((sector, index) => (
            <Table.Row key={index}>
              <Table.Cell py={0.5}>
                <Button
                  width={1.5}
                  height={1.5}
                  {...(sector.enabled
                    ? { style: { '--button-background': sector.colour } }
                    : { opacity: 0.3 })}
                  tooltip="Toggle Sector"
                  verticalAlign="middle"
                  onClick={() => toggleSector(index)}
                />
              </Table.Cell>
              <Table.Cell>
                <Box color="label">{sector.name}</Box>
              </Table.Cell>
              <Table.Cell px={2}>{sector.value}</Table.Cell>
              <Table.Cell>
                {sector.enabled && round(sector.portion, 0) + '%'}
              </Table.Cell>
            </Table.Row>
          ))}
        </Table>
      </Stack.Item>
    </Stack>
  );
};

const PieChartSector = (props: PieChartSectorProps) => {
  const radius = props.diameter / 2;
  const angle = (props.portion * 2 * Math.PI) / 100;
  const large_angle = angle > Math.PI ? 1 : 0;
  const dx = radius * Math.sin(angle);
  const dy = radius * -Math.cos(angle);

  return (
    <Tooltip
      content={`${props.name}: ${props.value} (${round(props.portion, 0)}%)`}
    >
      {props.portion === 100 ? (
        <circle
          className="PieChartSector"
          style={{ '--sector-colour': props.colour }}
          cx={radius}
          cy={radius}
          r={radius}
        />
      ) : (
        <path
          className="PieChartSector"
          style={{ '--sector-colour': props.colour }}
          d={`M 0 0 L 0 -${radius} A ${radius} ${radius} 0 ${large_angle} 1 ${dx} ${dy} Z`}
          transform={`translate(${radius}, ${radius}) rotate(${(props.offset * 360) / 100} 0 0)`}
        />
      )}
    </Tooltip>
  );
};
