'use client';

import { useState } from 'react';

export interface ColumnPoint {
  key: string;
  /** short text for the horizontal axis */
  label: string;
  /** full text for the tooltip */
  title: string;
  value: number;
}

interface ColumnChartProps {
  title: string;
  points: ColumnPoint[];
  formatValue: (value: number) => string;
  formatTick: (value: number) => string;
}

const MAX_AXIS_LABELS = 8;

/** Smallest round axis maximum whose half is a whole number */
function niceMax(value: number): number {
  if (value <= 2) return 2;
  const magnitude = 10 ** Math.floor(Math.log10(value));
  const step = [1, 2, 4, 6, 8, 10].find((s) => s * magnitude >= value) ?? 10;
  return Math.max(2, step * magnitude);
}

/** Keeps a label centred on its column without leaving the plot at the edges */
function anchorAt(index: number, count: number) {
  const percent = ((index + 0.5) / count) * 100;
  return { left: `${percent}%`, transform: `translateX(-${percent}%)` };
}

/** Single-series column chart: one column for every period in `points` */
export function ColumnChart({
  title,
  points,
  formatValue,
  formatTick,
}: ColumnChartProps) {
  const [active, setActive] = useState<number | null>(null);
  const max = niceMax(Math.max(0, ...points.map((p) => p.value)));
  const labelEvery = Math.ceil(points.length / MAX_AXIS_LABELS) || 1;
  const activePoint = active === null ? undefined : points[active];

  return (
    <figure>
      <figcaption className="mb-2 text-sm font-semibold text-slate-900">
        {title}
      </figcaption>
      <div className="flex gap-2">
        <div className="relative mt-10 h-44 w-14 shrink-0 text-right text-xs text-slate-500">
          {[1, 0.5, 0].map((fraction) => (
            <span
              key={fraction}
              className="absolute right-0 -translate-y-1/2 whitespace-nowrap tabular-nums"
              style={{ top: `${(1 - fraction) * 100}%` }}
            >
              {formatTick(max * fraction)}
            </span>
          ))}
        </div>
        <div className="min-w-0 flex-1 overflow-x-auto">
          <div style={{ minWidth: points.length * 7 }}>
            <div className="relative pt-10" onMouseLeave={() => setActive(null)}>
              {activePoint && active !== null && (
                <div
                  role="status"
                  className="pointer-events-none absolute top-0 z-10 whitespace-nowrap rounded-lg border border-slate-200 bg-white px-2.5 py-1 text-xs shadow-md"
                  style={anchorAt(active, points.length)}
                >
                  <span className="text-slate-500">{activePoint.title}: </span>
                  <span className="font-semibold text-slate-900">
                    {formatValue(activePoint.value)}
                  </span>
                </div>
              )}
              <div className="relative h-44">
                {[0, 50, 100].map((top) => (
                  <div
                    key={top}
                    className="absolute inset-x-0 border-t border-slate-200"
                    style={{ top: `${top}%` }}
                  />
                ))}
                <div className="relative flex h-full gap-[2px]">
                  {points.map((point, index) => (
                    <button
                      type="button"
                      key={point.key}
                      aria-label={`${point.title}: ${formatValue(point.value)}`}
                      onMouseEnter={() => setActive(index)}
                      onFocus={() => setActive(index)}
                      onBlur={() => setActive(null)}
                      className="flex h-full min-w-0 flex-1 items-end justify-center hover:bg-slate-100/60"
                    >
                      {point.value > 0 && (
                        <span
                          className="block w-full max-w-6 rounded-t bg-[#2a78d6]"
                          style={{
                            height: `${(point.value / max) * 100}%`,
                            minHeight: 2,
                          }}
                        />
                      )}
                    </button>
                  ))}
                </div>
              </div>
            </div>
            <div className="relative h-6 text-xs text-slate-500">
              {points.map((point, index) =>
                index % labelEvery === 0 ? (
                  <span
                    key={point.key}
                    className="absolute top-1 whitespace-nowrap"
                    style={anchorAt(index, points.length)}
                  >
                    {point.label}
                  </span>
                ) : null,
              )}
            </div>
          </div>
        </div>
      </div>
    </figure>
  );
}
