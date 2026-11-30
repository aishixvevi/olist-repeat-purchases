import csv
from datetime import date
from pathlib import Path

from matplotlib.backends.backend_agg import FigureCanvasAgg
from matplotlib.figure import Figure
from matplotlib.ticker import FuncFormatter, PercentFormatter


def main():
    directory = Path(__file__).resolve().parent
    start, end = date(2017, 1, 1), date(2018, 4, 1)
    with (directory / 'monthly_repeat_rate_90d.csv').open(
        encoding='utf-8-sig', newline=''
    ) as source:
        rows = [(date.fromisoformat(row['cohort_month']), row)
                for row in csv.DictReader(source)]
    cohorts = sorted((month, row) for month, row in rows if start <= month <= end)
    positions = range(len(cohorts))
    labels = [month.strftime('%m.%Y') for month, _ in cohorts]
    rates = [float(row['repeat_rate_90d_pct']) for _, row in cohorts]
    buyers = [int(row['buyers']) for _, row in cohorts]

    figure = Figure(figsize=(12, 6.5), layout='constrained')
    FigureCanvasAgg(figure)
    rate_axis, buyer_axis = figure.subplots(2, 1, sharex=True, height_ratios=[2, 1])
    rate_axis.plot(positions, rates, color='#146b77', marker='o', linewidth=2)
    rate_axis.set_title('Повторные покупки за 90 дней (январь 2017 — апрель 2018)',
                        loc='left', fontsize=15, pad=12)
    rate_axis.set_ylabel('Доля вернувшихся покупателей')
    rate_axis.set_ylim(bottom=0)
    rate_axis.yaxis.set_major_formatter(PercentFormatter(xmax=100, decimals=1))

    buyer_axis.bar(positions, buyers, color='#829bb5', width=0.7)
    buyer_axis.set_ylabel('Число покупателей')
    buyer_axis.set_xlabel('Месяц первой покупки')
    buyer_axis.set_xticks(positions, labels, rotation=45, ha='right')
    buyer_axis.yaxis.set_major_formatter(
        FuncFormatter(lambda value, _: f'{value:,.0f}'.replace(',', '\u202f'))
    )
    for axis in (rate_axis, buyer_axis):
        axis.set_axisbelow(True)
        axis.grid(axis='y', color='#e0e6eb')
        axis.spines[['top', 'right']].set_visible(False)

    figure.savefig(directory / 'repeat_rate_90d.png', dpi=160)


if __name__ == '__main__':
    main()
