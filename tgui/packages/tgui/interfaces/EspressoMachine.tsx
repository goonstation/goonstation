/**
 * @file
 * @copyright 2022 Saicchi
 * @author Saicchi (https://github.com/Saicchi)
 * @license ISC
 */

import {
  Box,
  Button,
  Flex,
  NoticeBox,
  Section,
  Tooltip,
} from 'tgui-core/components';

import { useBackend } from '../backend';
import { Window } from '../layouts';

export const DrinksList = (props) => {
  const { act } = useBackend();

  const { drinks } = props;

  return (
    <Flex wrap>
      {drinks.map((drink_name) => (
        <Flex.Item key={drink_name}>
          <Button
            key={drink_name}
            m="2px"
            fontSize="1.4rem"
            backgroundColor="brown"
            textAlign="center"
            onClick={() => act('pour', { drink_name: drink_name })}
          >
            {drink_name}
          </Button>
        </Flex.Item>
      ))}
    </Flex>
  );
};

export const MilkList = (props) => {
  const { act } = useBackend();

  const { milks, selected_milk } = props;

  return (
    <Flex wrap>
      {milks.map((milk_name) => (
        <Flex.Item key={milk_name}>
          <Button
            key={milk_name}
            m="2px"
            fontSize="1.4rem"
            textColor="black"
            backgroundColor="white"
            textAlign="center"
            onClick={() => act('select_milk', { milk_name: milk_name })}
          >
            {selected_milk === milk_name ? '☑ ' : '☐ '}
            {milk_name}
          </Button>
        </Flex.Item>
      ))}
    </Flex>
  );
};

export const ContainerButtons = (props) => {
  const { act } = useBackend();
  const { index } = props;

  return (
    <Flex>
      <Flex.Item nowrap>
        <Button
          icon="eject"
          color="blue"
          tooltip="Eject"
          mr="10px"
          onClick={() => act('eject', { cup_index: index })}
        />
        <Button
          icon="times"
          color="red"
          tooltip="Flush All"
          onClick={() => act('flush', { cup_index: index })}
        />
      </Flex.Item>
    </Flex>
  );
};

export const ReagentBlocks = (props) => {
  const { capacity, total, reagents } = props;

  return (
    <Flex mt="5px">
      {reagents.map((reagent) => (
        <Flex.Item grow={reagent.amount / capacity} key={reagent.name}>
          <Tooltip
            content={`${reagent.name} (${reagent.amount}u)`}
            position="bottom"
          >
            <Box
              width="100%"
              height="30px"
              px={0}
              my={0}
              backgroundColor={reagent.colour}
            />
          </Tooltip>
        </Flex.Item>
      ))}
      <Flex.Item grow={(capacity - total) / capacity} key="nothing">
        <Tooltip content={`Nothing (${capacity - total}u)`} position="bottom">
          <NoticeBox
            width="100%"
            height="30px"
            px={0}
            my={0}
            backgroundColor="rgba(0, 0, 0, 0)" // cool background effect reagent extractor has
          />
        </Tooltip>
      </Flex.Item>
    </Flex>
  );
};

export const DrinkContainer = (props) => {
  const { cup } = props;

  return (
    <Flex direction="column" mt="10px">
      <Flex>
        <ContainerButtons index={cup.index} />
        <Box as="span" fontSize="1.3rem" ml="15px">
          {`${cup.total} / ${cup.capacity}`}
        </Box>
      </Flex>
      <ReagentBlocks
        capacity={cup.capacity}
        total={cup.total}
        reagents={cup.reagents}
      />
    </Flex>
  );
};

interface EspressoMachineData {
  containers;
  drinks;
}

export const EspressoMachine = () => {
  const { data } = useBackend<EspressoMachineData>();

  const milkslist = data.milks;
  const selectedmilk = data.selected_milk;
  const drinkslist = data.drinks;
  const cupslist = data.containers.map((cup) => {
    return {
      capacity: cup['capacity'],
      index: cup['index'],
      total: cup['reagents'].reduce((total, reagent) => {
        return total + reagent[1];
      }, 0),
      reagents: cup['reagents'].map((reagent) => {
        return {
          name: reagent[0],
          amount: reagent[1],
          colour: `rgb(${reagent[2]},${reagent[3]},${reagent[4]})`,
        };
      }),
    };
  });

  return (
    <Window title="Espresso Machine" width={500} height={400} theme="ntos">
      <Window.Content>
        <Section title="Milks to use">
          <MilkList milks={milkslist} selected_milk={selectedmilk} />
        </Section>
        <Section title="Drinks">
          <DrinksList drinks={drinkslist} />
        </Section>
        <Section title="Cups">
          <Flex direction="column">
            {cupslist.map((cup) => (
              <DrinkContainer key={cup.index} cup={cup} />
            ))}
          </Flex>
        </Section>
      </Window.Content>
    </Window>
  );
};
