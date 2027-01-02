/**
 * @file
 * @copyright 2022
 * @author CodeJester (https://github.com/codeJester27)
 * @license ISC
 */

import React, { ReactNode } from 'react';
import {
  Box,
  Button,
  ColorBox,
  Divider,
  Flex,
  Icon,
  LabeledList,
  NoticeBox,
  ProgressBar,
  Section,
  Stack,
  Tooltip,
} from 'tgui-core/components';
import { BooleanLike } from 'tgui-core/react';

import { BoxProps } from '../../components/Box';
import { capitalize } from './stringUtils';
import { freezeTemperature } from './temperatureUtils';

export enum MatterState {
  Solid = 1,
  Liquid = 2,
  Gas = 3,
}

export const MatterStateIconMap = {
  [MatterState.Solid]: {
    icon: 'square',
    pr: 0.5,
  },
  [MatterState.Liquid]: {
    icon: 'tint',
    pr: 0.9,
  },
  [MatterState.Gas]: {
    icon: 'wind',
    pr: 0.5,
  },
};

export enum MethodState {
  Touch = 1,
  Ingest = 2,
  Inject = 3,
  Inhale = 4,
}

interface MethodStatMapDetails {
  application: string;
  icon: string;
  pr: number;
}

export const MethodStateIconMap: Record<MethodState, MethodStatMapDetails> = {
  [MethodState.Touch]: {
    application: 'Touch',
    icon: 'bandage',
    pr: 4,
  },
  [MethodState.Ingest]: {
    application: 'Ingest',
    icon: 'pills',
    pr: 4,
  },
  [MethodState.Inject]: {
    application: 'Inject',
    icon: 'syringe',
    pr: 4,
  },
  [MethodState.Inhale]: {
    application: 'Inhale',
    icon: 'lungs',
    pr: 4,
  },
};

export enum ReagentIconState {
  Circle = 1,
  Matter = 2,
  Method = 3,
}

export enum SortMapId {
  OrderAdded,
  VolumeDecending,
  VolumeAscending,
  AlphaAscending,
  AlphaDescending,
  Method,
}

interface SortMapEntry {
  id: SortMapId;
  icon: string;
  tooltip: string;
  compareFunction: (a: Reagent, b: Reagent) => number;
}

export const reagentSortMap: SortMapEntry[] = [
  {
    id: SortMapId.OrderAdded,
    icon: 'clock',
    tooltip: 'Order Added',
    compareFunction: () => 1,
  },
  {
    id: SortMapId.VolumeDecending,
    icon: 'sort-amount-down',
    tooltip: 'Volume (descending)',
    compareFunction: (a: Reagent, b: Reagent) => b.volume - a.volume,
  },
  {
    id: SortMapId.VolumeAscending,
    icon: 'sort-amount-up',
    tooltip: 'Volume (ascending)',
    compareFunction: (a: Reagent, b: Reagent) => a.volume - b.volume,
  },
  {
    id: SortMapId.AlphaAscending,
    icon: 'arrow-down-a-z',
    tooltip: 'A-Z',
    compareFunction: (a: Reagent, b: Reagent) => a.name.localeCompare(b.name),
  },
  {
    id: SortMapId.AlphaDescending,
    icon: 'arrow-up-a-z',
    tooltip: 'Z-A',
    compareFunction: (a: Reagent, b: Reagent) => b.name.localeCompare(a.name),
  },
  {
    id: SortMapId.Method,
    icon: 'kit-medical',
    tooltip: 'Route of Administration',
    compareFunction: (a: Reagent, b: Reagent) =>
      (a.method ?? MethodState.Inject) - (b.method ?? MethodState.Inject),
  },
];
export interface ReagentContainer {
  name?: string;
  id?: string;
  maxVolume: number;
  totalVolume: number;
  finalColor: string;
  temperature?: number;
  contents?: Reagent[];
  fake?: BooleanLike;
}

export interface Reagent {
  name: string;
  id: string;
  volume: number;
  colorR: number;
  colorG: number;
  colorB: number;
  state?: MatterState;
  method?: MethodState;
  overdose?: number;
}

export const NoContainer: ReagentContainer = {
  name: 'No Beaker Inserted',
  contents: [],
  id: 'inserted',
  maxVolume: 100,
  totalVolume: 0,
  finalColor: '#000000',
  temperature: freezeTemperature,
  fake: true,
};

const reagentsEqual = (a: Reagent, b: Reagent): boolean => {
  if (a === b) {
    return true;
  }
  if (
    !a ||
    !b ||
    a.volume !== b.volume ||
    a.name !== b.name ||
    a.id !== b.id ||
    a.colorR !== b.colorR ||
    a.colorG !== b.colorG ||
    a.colorB !== b.colorB
  ) {
    // a property used by ReagentGraph/List has changed, update
    return false;
  }
  return true;
};

const containersEqual = (
  a: ReagentContainer | null,
  b: ReagentContainer | null,
): boolean => {
  if (a === b) {
    return true; // same object or both null, no update
  }
  if (a === null || b === null) {
    return false; // only one object is null, update
  }
  if (
    a.totalVolume !== b.totalVolume ||
    a.finalColor !== b.finalColor ||
    a.maxVolume !== b.maxVolume
  ) {
    return false;
  } // a property used by ReagentGraph/List has changed, update
  if (a.contents?.length !== b.contents?.length) {
    return false; // different number of reagents, update
  }
  if (a.contents && b.contents) {
    for (let i = 0; i < a.contents.length; i++) {
      if (!reagentsEqual(a.contents[i], b.contents[i])) {
        return false; // one of the reagents has changed, update
      }
    }
  }
  return true;
};

interface ReagentInfoProps extends BoxProps {
  /**
   * The reagent container object to use. The ui_describe_reagents proc can generate an object like this.
   */
  container: ReagentContainer | null;
  /**
   * Optional sort function for the reagents.
   */
  sort?: (a: Reagent, b: Reagent) => number;
}

interface ReagentGraphProps extends ReagentInfoProps {}

export const ReagentGraph = React.memo(
  (props: ReagentGraphProps) => {
    const { className: _className, height, sort, ...rest } = props;
    const container = props.container ?? NoContainer;
    const { contents = [], maxVolume, totalVolume, finalColor } = container;
    const maybeSortedContents = sort ? [...contents].sort(sort) : contents;
    rest.height = height || '50px';

    return (
      <Box {...rest}>
        <Flex height="100%" direction="column">
          <Flex.Item grow>
            <Flex height="100%">
              {maybeSortedContents.map((reagent) => (
                <Flex.Item grow={reagent.volume / maxVolume} key={reagent.id}>
                  <Tooltip
                    content={`${reagent.name} (${reagent.volume}u)`}
                    position="bottom"
                  >
                    <Box
                      px={0}
                      my={0}
                      height="100%"
                      backgroundColor={`rgb(${reagent.colorR}, ${reagent.colorG}, ${reagent.colorB})`}
                    />
                  </Tooltip>
                </Flex.Item>
              ))}
              <Flex.Item grow={(maxVolume - totalVolume) / maxVolume}>
                <Tooltip
                  content={`Nothing${container.fake ? '' : ` (${maxVolume - totalVolume}u)`}`}
                  position="bottom"
                >
                  <NoticeBox
                    px={0}
                    my={0}
                    height="100%"
                    backgroundColor="rgba(0, 0, 0, 0)" // invisible noticebox kind of nice
                  />
                </Tooltip>
              </Flex.Item>
            </Flex>
          </Flex.Item>
          <Flex.Item>
            <Tooltip
              content={
                (
                  <Box>
                    <ColorBox color={finalColor} /> Current Mixture Color
                  </Box>
                ) as unknown as string // Elements/ReactNodes work in Tooltip.content anyways.
              }
              position="bottom"
            >
              <Box
                height="14px" // same height as a Divider
                backgroundColor={
                  maybeSortedContents.length ? finalColor : 'rgba(0, 0, 0, 0.1)'
                }
                textAlign="center"
              >
                {container.fake || (
                  <Box as="span" backgroundColor="rgba(0, 0, 0, 0.5)" px={1}>
                    {`${totalVolume}/${maxVolume}`}
                  </Box>
                )}
              </Box>
            </Tooltip>
          </Flex.Item>
        </Flex>
      </Box>
    );
  },
  (a: ReagentGraphProps, b: ReagentGraphProps) => {
    for (const i in a) {
      if (i === 'container') continue;
      if (!(i in b)) {
        return false;
      }
    }
    for (const i in b) {
      if (i === 'container') continue;
      if (a[i] !== b[i]) {
        return false;
      }
    }
    return containersEqual(a.container, b.container);
  },
);

interface ReagentListProps extends ReagentInfoProps {
  /**
   * Allows you to render elements (such as buttons) for each reagent in the list.
   */
  renderButtons?(reagent: Reagent): ReactNode;
  /**
   * If you are using the renderButtons property, and you want the buttons to change based on certain dependency
   * value(s), pass the value(s) to this property (in an array if there are multiple dependency values).
   */
  renderButtonsDeps?: string | number | boolean | (string | number | boolean)[];
  /**
   * Whether or not to show the matter state of the elements in the list.
   */
  showState?: BooleanLike;
}

export const ReagentList = React.memo(
  (props: ReagentListProps) => {
    const {
      className = '',
      renderButtons,
      sort,
      showState,
      height,
      ...rest
    } = props;
    const container = props.container ?? NoContainer;
    const { contents = [] } = container;
    const maybeSortedContents = sort ? [...contents].sort(sort) : contents;

    return (
      <Section scrollable={height !== 'auto'}>
        <Box {...rest}>
          {maybeSortedContents.length ? (
            contents.map((reagent) => (
              <Flex key={reagent.id} mb={0.2} align="center">
                <Flex.Item grow>
                  <Icon
                    pr={
                      showState && reagent.state
                        ? MatterStateIconMap[reagent.state].pr
                        : 0.9
                    }
                    name={
                      showState && reagent.state
                        ? MatterStateIconMap[reagent.state].icon
                        : 'circle'
                    }
                    style={{
                      textShadow: '0 0 3px #000',
                    }}
                    color={`rgb(${reagent.colorR}, ${reagent.colorG}, ${reagent.colorB})`}
                  />
                  {`( ${reagent.volume}u ) ${reagent.name}`}
                  {reagent.overdose
                    ? reagent.volume > reagent.overdose && (
                        <span style={{ color: 'red' }}> - Overdose!</span>
                      )
                    : null}
                </Flex.Item>
                {renderButtons && (
                  <Flex.Item nowrap>{renderButtons(reagent)}</Flex.Item>
                )}
              </Flex>
            ))
          ) : (
            <Box color="label">
              <Icon
                pr={0.9}
                name="circle-o"
                style={{
                  textShadow: '0 0 3px #000',
                }}
              />
              Empty
            </Box>
          )}
        </Box>
      </Section>
    );
  },
  (a: ReagentListProps, b: ReagentListProps) => {
    for (const i in a) {
      if (i === 'container' || i === 'renderButtons') continue;
      if (!(i in b)) {
        return false;
      }
    }
    for (const i in b) {
      if (i === 'container' || i === 'renderButtons') continue;
      if (
        i === 'renderButtonsDeps' &&
        typeof a.renderButtonsDeps === 'object' &&
        typeof b.renderButtonsDeps === 'object'
      ) {
        // The renderButtonsDeps is an array in the previous and next props, so perform a shallow difference check
        const aDeps = a.renderButtonsDeps;
        const bDeps = b.renderButtonsDeps;
        if (aDeps.length !== bDeps.length) {
          return false;
        }
        let j;
        for (j in aDeps) {
          if (aDeps[j] !== bDeps[j]) {
            return false;
          }
        }
        // There is no difference between the deps
        continue;
      }
      if (a[i] !== b[i]) {
        return false;
      }
    }
    return containersEqual(a.container, b.container);
  },
);

interface ReagentIconProps {
  reagent: Reagent;
  showState: ReagentIconState;
}

export const ReagentIcon = (props: ReagentIconProps) => {
  const { showState, reagent } = props;
  return (
    <>
      {showState === ReagentIconState.Circle && (
        <ReagentShapeIcon reagent={reagent} />
      )}
      {showState === ReagentIconState.Matter && (
        <ReagentMatterIcon reagent={reagent} />
      )}
      {showState === ReagentIconState.Method && (
        <ReagentMethodIcon reagent={reagent} />
      )}
    </>
  );
};

interface SpecificReagentIconProps {
  reagent: Reagent;
}

const ReagentShapeIcon = (props: SpecificReagentIconProps) => {
  const { reagent } = props;
  return (
    <Icon
      pr={0.9}
      name={'circle'}
      style={{
        textShadow: '0 0 3px #000',
      }}
      color={`rgb(${reagent.colorR}, ${reagent.colorG}, ${reagent.colorB})`}
    />
  );
};

const ReagentMatterIcon = (props: SpecificReagentIconProps) => {
  const { reagent } = props;
  return (
    <Icon
      pr={reagent.state ? MatterStateIconMap[reagent.state].pr : 0.9}
      name={reagent.state ? MatterStateIconMap[reagent.state].icon : 'circle'}
      style={{
        textShadow: '0 0 3px #000',
      }}
      color={`rgb(${reagent.colorR}, ${reagent.colorG}, ${reagent.colorB})`}
    />
  );
};
const ReagentMethodIcon = (props: SpecificReagentIconProps) => {
  const { reagent } = props;
  return (
    <Tooltip
      content={
        reagent.method
          ? MethodStateIconMap[reagent.method].application
          : 'Unknown'
      }
    >
      <Icon
        pr={reagent.method ? MethodStateIconMap[reagent.method].pr : 4}
        name={
          reagent.method ? MethodStateIconMap[reagent.method].icon : 'circle'
        }
        style={{
          textShadow: '0 0 3px #000',
        }}
        color={`rgb(${reagent.colorR}, ${reagent.colorG}, ${reagent.colorB})`}
      />
    </Tooltip>
  );
};

export const ReagentBar = (props: ReagentInfoProps) => {
  const { className = '', container, ...rest } = props;
  if (!container) {
    return null;
  }
  const { maxVolume, totalVolume, finalColor } = container;
  return (
    <Stack align="center" pb={1}>
      <Stack.Item>
        <Box textAlign="right" width="4em">
          {`${totalVolume}u`}
        </Box>
      </Stack.Item>
      <Stack.Item grow>
        <ProgressBar
          {...rest}
          value={totalVolume}
          minValue={0}
          maxValue={maxVolume}
          color={finalColor}
        />
      </Stack.Item>
      <Stack.Item>
        <Box textAlign="left" width="4em">
          {`${maxVolume}u`}
        </Box>
      </Stack.Item>
    </Stack>
  );
};

interface AvailableReagentsProps extends ReagentInfoProps {
  onReagentClick: (reagent_id: string) => void;
  disabled: BooleanLike;
  chem_library: Record<string, string>;
  show_unavailable?: BooleanLike;
}

export const AvailableReagents = React.memo(
  (props: AvailableReagentsProps) => {
    const { sort, chem_library, onReagentClick, show_unavailable, disabled } =
      props;
    const container = props.container ?? NoContainer;
    const { contents = [] } = container;
    const maybeSortedContents = sort ? [...contents].sort(sort) : contents;

    return (
      <Stack vertical fill>
        <Stack.Item grow>
          <Stack wrap scrollable>
            {maybeSortedContents?.map(
              (reagent: Reagent) =>
                (reagent.volume > 0 || show_unavailable) && (
                  <Stack.Item key={reagent.id}>
                    <Tooltip
                      position="top"
                      content={
                        <ReagentMedicalTooltipContents
                          reagent={reagent}
                          chem_library={chem_library}
                        />
                      }
                    >
                      <Button
                        className="chem-dispenser__dispense-buttons"
                        disabled={disabled || reagent.volume === 0}
                        align="left"
                        minWidth="180px"
                        m={0.1}
                        onClick={() => {
                          onReagentClick(reagent.id);
                        }}
                      >
                        <Icon
                          size={1.3}
                          verticalAlign="middle"
                          color={`rgba(${reagent.colorR},${reagent.colorG},${reagent.colorB}, 1)`}
                          name={
                            reagent.method
                              ? MethodStateIconMap[reagent.method].icon
                              : 'circle'
                          }
                          style={{
                            textShadow: '0 0 2px #000',
                          }}
                          pr={
                            reagent.method
                              ? MethodStateIconMap[reagent.method].pr
                              : 0.9
                          }
                        />
                        {reagent.name}
                      </Button>
                    </Tooltip>
                  </Stack.Item>
                ),
            )}
          </Stack>
        </Stack.Item>
      </Stack>
    );
  },
  (a: AvailableReagentsProps, b: AvailableReagentsProps) => {
    for (const i in a) {
      if (i === 'container' || i === 'renderButtons') continue;
      if (!(i in b)) {
        return false;
      }
    }
    for (const i in b) {
      if (i === 'container' || i === 'renderButtons') continue;
      if (
        i === 'renderButtonsDeps' &&
        typeof a.renderButtonsDeps === 'object' &&
        typeof b.renderButtonsDeps === 'object'
      ) {
        // The renderButtonsDeps is an array in the previous and next props, so perform a shallow difference check
        const aDeps = a.renderButtonsDeps;
        const bDeps = b.renderButtonsDeps;
        if (aDeps.length !== bDeps.length) {
          return false;
        }
        let j;
        for (j in aDeps) {
          if (aDeps[j] !== bDeps[j]) {
            return false;
          }
        }
        // There is no difference between the deps
        continue;
      }
      if (a[i] !== b[i]) {
        return false;
      }
    }
    return containersEqual(a.container, b.container);
  },
);

interface ReagentMedicalTooltipContentsProps {
  reagent: Reagent;
  chem_library: Record<string, string>;
}

const ReagentMedicalTooltipContents = (
  props: ReagentMedicalTooltipContentsProps,
) => {
  const { reagent, chem_library } = props;
  return (
    <Box>
      <Box inline bold style={{ textTransform: 'capitalize' }}>
        {reagent.name}
        {!!reagent.method &&
          ` - ${MethodStateIconMap[reagent.method].application}`}
        {reagent.overdose ? ` (OD: ${reagent.overdose}u)` : ''}
      </Box>
      <Divider />
      {chem_library[reagent.name]}
    </Box>
  );
};

interface ReagentNetworkListProps extends ReagentInfoProps {
  show_unavailable: BooleanLike;
  show_unrequested: BooleanLike;
  req_reagents: string[];
  chem_library: Record<string, string>; // static
}

export const ReagentNetworkList = React.memo(
  (props: ReagentNetworkListProps) => {
    const {
      sort,
      renderButtons,
      req_reagents,
      chem_library,
      show_unavailable,
      show_unrequested,
      ...rest
    } = props;
    const container = props.container ?? NoContainer;
    const { contents = [], maxVolume, totalVolume } = container;
    const maybeSortedContents = sort ? [...contents].sort(sort) : contents;
    const maxIndividualVolume = container.contents?.length
      ? container.contents?.reduce((prevValue: Reagent, nextValue: Reagent) => {
          return prevValue.volume > nextValue.volume ? prevValue : nextValue;
        }).volume
      : 0;

    return (
      <Section scrollable fill>
        <Box {...rest}>
          <LabeledList>
            <LabeledList.Item
              className="candystripe"
              label={
                <Box>
                  <Icon name="droplet" /> Total Network Storage
                </Box>
              }
            >
              <Stack.Item grow>
                <ProgressBar
                  value={totalVolume}
                  minValue={0}
                  maxValue={maxVolume}
                >
                  <Box align="left">
                    {totalVolume}/{maxVolume}u
                  </Box>
                </ProgressBar>
              </Stack.Item>
            </LabeledList.Item>
            {maybeSortedContents?.map(
              (reagent: Reagent) =>
                (reagent.volume > 0 || show_unavailable) &&
                (show_unrequested || req_reagents.includes(reagent.id)) && (
                  <Tooltip
                    key={reagent.id}
                    content={
                      <ReagentMedicalTooltipContents
                        reagent={reagent}
                        chem_library={chem_library}
                      />
                    }
                  >
                    <LabeledList.Item
                      className="candystripe"
                      buttons={renderButtons}
                      label={
                        <Tooltip
                          content={
                            <ReagentMedicalTooltipContents
                              reagent={reagent}
                              chem_library={chem_library}
                            />
                          }
                        >
                          <Box>
                            <ReagentIcon
                              reagent={reagent}
                              showState={ReagentIconState.Method}
                            />
                            {capitalize(reagent.name)}
                          </Box>
                        </Tooltip>
                      }
                    >
                      <Stack fill>
                        <Tooltip
                          content={
                            <ReagentMedicalTooltipContents
                              reagent={reagent}
                              chem_library={chem_library}
                            />
                          }
                        >
                          <Stack.Item grow>
                            <ProgressBar
                              value={reagent.volume}
                              minValue={0}
                              maxValue={maxIndividualVolume}
                            >
                              <Box align="left">{reagent.volume}u</Box>
                            </ProgressBar>
                          </Stack.Item>
                        </Tooltip>
                        {renderButtons && (
                          <Stack.Item nowrap>
                            {renderButtons(reagent)}
                          </Stack.Item>
                        )}
                      </Stack>
                    </LabeledList.Item>
                  </Tooltip>
                ),
            )}
          </LabeledList>
        </Box>
      </Section>
    );
  },
  (a: ReagentNetworkListProps, b: ReagentNetworkListProps) => {
    for (const i in a) {
      if (i === 'container' || i === 'renderButtons') continue;
      if (!(i in b)) {
        return false;
      }
    }
    for (const i in b) {
      if (i === 'container' || i === 'renderButtons') continue;
      if (
        i === 'renderButtonsDeps' &&
        typeof a.renderButtonsDeps === 'object' &&
        typeof b.renderButtonsDeps === 'object'
      ) {
        // The renderButtonsDeps is an array in the previous and next props, so perform a shallow difference check
        const aDeps = a.renderButtonsDeps;
        const bDeps = b.renderButtonsDeps;
        if (aDeps.length !== bDeps.length) {
          return false;
        }
        let j;
        for (j in aDeps) {
          if (aDeps[j] !== bDeps[j]) {
            return false;
          }
        }
        // There is no difference between the deps
        continue;
      }
      if (a[i] !== b[i]) {
        return false;
      }
    }
    return containersEqual(a.container, b.container);
  },
);
