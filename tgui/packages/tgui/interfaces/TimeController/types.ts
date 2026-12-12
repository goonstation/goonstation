/**
 * @file
 * @copyright 2026
 * @author DisturbHerb (https://github.com/disturbherb/)
 * @license MIT
 */

import { BooleanLike } from 'tgui-core/react';

export type TimeControllerData = {
  date: string;
  realDate: string;

  mirrorRealTime: BooleanLike;
  useDisplayYear: BooleanLike;

  displayYear: number;
  stepSize: number;
  stepUnit: number;
};
