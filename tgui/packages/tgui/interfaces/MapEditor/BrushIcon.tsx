/**
 * @file
 * @copyright 2026
 * @author Sovexe (https://github.com/Sovexe)
 */

import type { ComponentProps } from 'react';
import { Box, ColorBox, DmIcon, Icon, ImageButton } from 'tgui-core/components';

import type { Brush } from './types';

export const TILE_SIZE = 32;

export const Sprite = ({
  brush,
  size = TILE_SIZE,
}: {
  brush?: Brush;
  size?: number;
}) => {
  const fallback = <Icon name="cube" color="label" />;
  if (!brush?.icon) return fallback;
  return (
    <DmIcon
      icon={brush.icon}
      icon_state={brush.state || ''}
      direction={brush.dir}
      fallback={fallback}
      width={size + 'px'}
      height={size + 'px'}
      verticalAlign="middle"
    />
  );
};

type BrushButtonProps = ComponentProps<typeof ImageButton> & { brush: Brush };

export const BrushButton = ({
  brush,
  children,
  imageSize = TILE_SIZE * 2,
  ...props
}: BrushButtonProps) => {
  const { icon, state, dir, tint } = brush;
  // sim walls use "" for their icon state, which ImageButton skips
  const defaultIcon = icon && !state && Byond.iconRefMap?.[icon];
  return (
    <ImageButton
      imageSize={imageSize}
      dmIcon={icon}
      dmIconState={state}
      dmDirection={dir}
      imageSrc={defaultIcon ? defaultIcon + '?state=&dir=' + dir : undefined}
      fallbackIcon="cube"
      buttonsAlt={
        brush.path.startsWith('/turf/unsimulated/') ? (
          <Box textAlign="right" width={imageSize + 'px'}>
            <Icon name="exclamation-triangle" color="bad" />
          </Box>
        ) : (
          tint && <ColorBox color={tint} />
        )
      }
      {...props}
    >
      <Box as="span" preserveWhitespace>
        {children}
      </Box>
    </ImageButton>
  );
};
