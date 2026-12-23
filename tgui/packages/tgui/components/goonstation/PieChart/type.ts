/**
 * @file
 * @copyright 2026
 * @author Mr. Moriarty (https://github.com/Mister-Moriarty)
 * @license MIT
 */

export interface PieChartProps {
  sectors: Record<string, number>;
  diameter: number;
}

export interface PieChartSectorProps {
  name: string;
  value: number;
  portion: number;
  colour: string;
  diameter: number;
  enabled: boolean;
  offset: number;
}
