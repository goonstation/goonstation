/**
 * @file
 * @copyright 2026
 * @author DisturbHerb (https://github.com/disturbherb/)
 * @license MIT
 */

import { BooleanLike } from 'tgui-core/react';

export interface DateControllerData {
  currentlyEditing: BooleanLike;

  dateRealWorld: DateProps;
  dateRealWorldText: string;
  date: DateProps;
  dateText: string;

  useRealWorldDate: BooleanLike;
  useDisplayYear: BooleanLike;
  displayYear: number;
  stepSize: number;
  stepUnit: string;
}

export interface DateProps {
  year: string;
  month: string;
  day: string;
  hours: string;
  minutes: string;
  seconds: string;
  timezone: string;
}
