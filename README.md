# Документация к дополнительным материалам

Приложение к [статье Тымченко Е.И. «Инфляционные ожидания участников финансового рынка: измерение, интерпретация, заякоренность», Деньги и Кредит, 2026; №3](https://rjmf.econs.online/2026/3/financial-market-participants-inflation-expectations/) — оценки инфляционных ожиданий финансового рынка России на данных долгового рынка. [Интерактивный дашборд можно посмотреть здесь](https://www.econfun.ru/dashboard/).

Проект состоит из **четырёх частей**:

1. **R, шаги 1–2** — загрузка котировок ОФЗ с MOEX и расчёт инфляционных ожиданий по пяти наборам облигаций.
2. **R, шаг 3** — SSM-модель (MARSS): единая мера ожиданий финансового рынка.
3. **R, шаг 4** — сбор месячной таблицы для байесовской модели: новостной индекс и ожидания домохозяйств (данные Банка России) + агрегированные ожидания рынка.
4. **Julia** — байесовская модель заякоренности ожиданий (Pluto-ноутбук `model.jl`).

**Репозиторий:** [github.com/ETymch/Market-Based-Inflation-Expectations-in-Russia](https://github.com/ETymch/Market-Based-Inflation-Expectations-in-Russia)

---

## Скачивание данных

Файлы обновляются в ветке `main`. Для дашбордов, скриптов и внешних приложений удобнее брать **raw-URL** (прямая ссылка на файл):

    https://raw.githubusercontent.com/ETymch/Market-Based-Inflation-Expectations-in-Russia/main/<путь>

| Файл | Частота | Скачать |
|------|---------|---------|
| `data_output/ie_full.parquet` | день | [raw](https://raw.githubusercontent.com/ETymch/Market-Based-Inflation-Expectations-in-Russia/main/data_output/ie_full.parquet) |
| `data_output/inflation_expectations.parquet` | день | [raw](https://raw.githubusercontent.com/ETymch/Market-Based-Inflation-Expectations-in-Russia/main/data_output/inflation_expectations.parquet) |
| `data_input/news_index.parquet` | месяц | [raw](https://raw.githubusercontent.com/ETymch/Market-Based-Inflation-Expectations-in-Russia/main/data_input/news_index.parquet) |
| `data_input/household_expectations.parquet` | месяц | [raw](https://raw.githubusercontent.com/ETymch/Market-Based-Inflation-Expectations-in-Russia/main/data_input/household_expectations.parquet) |
| `Julia/ie_turing_model_data.csv` | месяц | [raw](https://raw.githubusercontent.com/ETymch/Market-Based-Inflation-Expectations-in-Russia/main/Julia/ie_turing_model_data.csv) |
| `Julia/model_anchor_output_mon.csv` | месяц | [raw](https://raw.githubusercontent.com/ETymch/Market-Based-Inflation-Expectations-in-Russia/main/Julia/model_anchor_output_mon.csv) |
| `Julia/model_anchor_output.parquet` | MCMC | [raw](https://raw.githubusercontent.com/ETymch/Market-Based-Inflation-Expectations-in-Russia/main/Julia/model_anchor_output.parquet) |

Кратко о содержимом:

- **`ie_full.parquet`** — `ie`, `beir`, `lp`, `up` для наборов 52001…52005 (wide: суффиксы `_52001` … `_52005`).
- **`inflation_expectations.parquet`** — общий фактор `ie` и остатки состояний `state_residuals` (MARSS).
- **`news_index.parquet`** / **`household_expectations.parquet`** — новостной индекс и ожидания домохозяйств (CBR).
- **`model_anchor_output_mon.csv`** — якорь `ie_anchor`, горизонт `horizon_H`, отклонение `deviation` (удобно для дашбордов).
- **`model_anchor_output.parquet`** — полная MCMC-выдача (12 цепей × 2 000 итераций, NUTS).

---

## Структура проекта

    .
    ├── R/
    │   ├── 1_refresh_moex.R                    # шаг 1: выгрузка истории ОФЗ с MOEX ISS
    │   ├── 2_data_prep.R                       # шаг 2: расчёт IE по 5 наборам ОФЗ
    │   ├── 3_model_expectations_ch_2.R         # шаг 3: MARSS — общий фактор ожиданий
    │   ├── 4_build_df_part_4.R                 # шаг 4: месячная таблица для Julia
    │   ├── functions/
    │   │   ├── function_ofz_table.R            # склейка CSV одной облигации
    │   │   ├── function_make_ie.R              # BEIR, премия за ликвидность, IE
    │   │   ├── function_refresh_ni.R           # обновление новостного индекса (CBR)
    │   │   └── function_refresh_consumers_ie.R # обновление ожиданий домохозяйств (CBR)
    │   └── plots/
    │       ├── plot_1.R … plot_6.R             # рисунки для статьи
    │       └── extra/                          # дополнительные графики (не в git)
    ├── Julia/
    │   ├── model.jl                            # код модели (экспорт из Pluto)
    │   ├── ie_turing_model_data.csv            # вход модели (создаёт шаг 4)
    │   ├── model_anchor_output.parquet         # полная MCMC-выдача
    │   └── model_anchor_output_mon.csv         # месячная сводка: якорь, H, отклонение
    ├── data_input/
    │   ├── data_daily/                         # сырые CSV с MOEX (не в git, шаг 1)
    │   ├── news_index.parquet                  # новостной индекс (шаг 4 / refresh)
    │   └── household_expectations.parquet      # ожидания домохозяйств (шаг 4 / refresh)
    ├── data_output/
    │   ├── ie_full.parquet                     # ежедневные IE по 5 наборам ОФЗ
    │   └── inflation_expectations.parquet      # фактор MARSS + остатки состояний
    ├── figures/                                # SVG-графики
    ├── fonts/                                  # шрифты для ggplot
    ├── .gitignore
    └── Inflation_Expectations_RJMF_2026.Rproj

Все относительные пути рассчитаны на **корень проекта** (папка с `.Rproj`). Запускайте скрипты из RStudio Project или после `setwd()` в корень.

---

## Пайплайн

    MOEX ISS                          Банк России (CBR)
       │                                    │
       ▼                                    │
    1_refresh_moex.R                         │
       │  data_input/data_daily/             │
       ▼                                    │
    2_data_prep.R                            │
       │  data_output/ie_full.parquet        │
       ▼                                    │
    3_model_expectations_ch_2.R              │
       │  data_output/inflation_expectations.parquet
       ▼                                    ▼
    4_build_df_part_4.R  ◄────  refresh_news_index()
       │                        refresh_consumers_ie()
       │  Julia/ie_turing_model_data.csv
       ▼
    Julia/model.jl
       │  Julia/model_anchor_output.parquet
       │  Julia/model_anchor_output_mon.csv
       ▼
    R/plots/plot_*.R  ──►  figures/plot_*.svg

**Если нужны только готовые данные** — достаточно файлов в `data_output/` и `Julia/` (они лежат в репозитории). Полный пересчёт требует шагов 1–4 и Julia.

---

## Как запускать

### Полный пересчёт (из корня проекта)

    # 1. (опционально) обновить сырые котировки ОФЗ с MOEX
    source("R/1_refresh_moex.R")

    # 2. собрать IE по пяти наборам ОФЗ
    source("R/2_data_prep.R")

    # 3. оценить факторную модель ожиданий (MARSS)
    source("R/3_model_expectations_ch_2.R")

    # 4. обновить данные CBR и собрать таблицу для Julia
    source("R/4_build_df_part_4.R")

    # 5. байесовская модель (Julia, Pluto-ноутбук model.jl)
    #    → Julia/model_anchor_output.parquet
    #    → Julia/model_anchor_output_mon.csv

    # 6. рисунки
    source("R/plots/plot_1.R")
    source("R/plots/plot_2.R")
    source("R/plots/plot_3.R")   # inflation_expectations.parquet
    source("R/plots/plot_4.R")   # model_anchor_output_mon.csv
    source("R/plots/plot_5.R")   # model_anchor_output_mon.csv
    source("R/plots/plot_6.R")   # model_anchor_output.parquet

Выход графиков: `figures/plot_N.svg`.

---

## Ключевые функции

**`ofz_table(folder)`** — читает все CSV в папке облигации, строит ряд `date` / `yield` / …

**`make_ie(ofz_nom, ofz_inf, ofz_on_the_run, ofz_off_the_run)`** — по четырём рядам считает BEIR, премию за ликвидность и инфляционные ожидания `ie`.

**`refresh_news_index()`** — скачивает xlsx новостного индекса с cbr.ru, сохраняет `data_input/news_index.parquet`.

**`refresh_consumers_ie()`** — скачивает xlsx инфляционных ожиданий домохозяйств с cbr.ru, сохраняет `data_input/household_expectations.parquet`.

---

## Что не в git

См. `.gitignore`: сырые CSV MOEX (`data_input/data_daily/`), временные xlsx CBR, служебные файлы RStudio (`.Rproj.user/`), Synology (`.stfolder/`), черновые графики.

---

## Изменения

В сентябре 2026 г. погашена облигация ОФЗ ПД 26219, которая входила в набор облигаций на основе ОФЗ ИН 52002. Сама ОФЗ ИН 52002 будет погашена в феврале 2028 г. С сентября 2026 г. этот набор участвует в оценке ожиданий финансового рынка лишь ретроспективно, так же, как и набор на основе ОФЗ ИН 52001. При обновлении от 04.10.2026 в код внесены небольшие изменения, которые позволяют это учитывать.

---

## Лицензия / цитирование

Тымченко Е. Инфляционные ожидания участников финансового рынка: измерение, интерпретация, заякоренность // Деньги и кредит. — 2026. — №3.

[Ссылка на статью](https://rjmf.econs.online/2026/3/financial-market-participants-inflation-expectations/)