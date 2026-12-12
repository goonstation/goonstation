/**
 * @file
 * @copyright 2026
 * @author DisturbHerb (https://github.com/disturbherb/)
 * @license MIT
 */

import { BooleanLike } from 'tgui-core/react';

export interface TimeControllerData {
  date: string;
  dateText: string;
  dateRealTime: string;
  dateRealTimeText: string;
  dateOverride: string;
  dateOverrideText: string;

  mirrorRealTime: BooleanLike;
  useDisplayYear: BooleanLike;

  displayYear: number;
  stepSize: number;
  stepUnit: number;
}
