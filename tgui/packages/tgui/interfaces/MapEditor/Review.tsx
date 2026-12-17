import {
  Box,
  Button,
  LabeledList,
  NoticeBox,
  Section,
  Stack,
} from 'tgui-core/components';
import { pluralize } from 'tgui-core/string';

import { useEditor } from './useEditor';

export const ReviewActions = (props: {
  expanded: boolean;
  onToggle: () => void;
}) => {
  const { data, button, run } = useEditor();
  const { blocked, reviewId, strokes } = data;
  const warnings = Object.entries(data.warnings || {});
  const warned = !!warnings.length;
  const Apply = warned ? Button.Confirm : Button;
  const focus = blocked ? 'Locate problem tile - F' : 'Focus on edit - F';

  return (
    <>
      <Box bold>
        {!!strokes && `${strokes} queued ${pluralize('stroke', strokes)} - `}
        {data.changes} {pluralize('change', data.changes)} on {data.affected}{' '}
        {pluralize('tile', data.affected)}
      </Box>
      <Stack wrap>
        <Apply
          key={reviewId}
          icon={warned ? 'exclamation-triangle' : 'check'}
          color={warned ? 'average' : 'good'}
          disabled={data.busy}
          onClick={() => run('apply', { id: reviewId })}
        >
          {blocked && !warned ? 'Retry' : 'Apply'} (Y)
        </Apply>
        {button('cancel', '', 'Esc', {
          content: strokes ? 'Discard' : 'Cancel',
        })}
        {button('focusView', 'expand', focus)}
        {!!strokes && (
          <Button selected={props.expanded} onClick={props.onToggle}>
            Details
          </Button>
        )}
      </Stack>
      {warned && (
        <NoticeBox danger>
          {warnings.map(([warning, count]) => (
            <div key={warning}>
              {count > 1 && <strong>{count} x </strong>}
              {warning}
            </div>
          ))}
        </NoticeBox>
      )}
      {!props.expanded && !!data.mobSpawns && (
        <Box color="average">Undo skips spawned mobs.</Box>
      )}
    </>
  );
};

export const Review = () => {
  const { data } = useEditor();
  const title = data.replay === 'Undo' ? 'Changes to undo' : 'Changes';
  return (
    <Section fill scrollable title={title}>
      <NoticeBox>
        <Box bold>
          {data.replay && data.replay + ' '}
          {data.pending}
        </Box>
        {!!data.destructive && 'Undo restores types and positions only.'}
        {!!data.mobSpawns && ' Undo skips spawned mobs.'}
      </NoticeBox>
      <LabeledList>
        {Object.entries(data.summary || {}).map(([description, count]) => (
          <LabeledList.Item key={description} label={count + ' x'}>
            {description}
          </LabeledList.Item>
        ))}
      </LabeledList>
    </Section>
  );
};
