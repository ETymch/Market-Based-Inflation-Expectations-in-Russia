library(tidyverse)
library(arrow)
library(imputeTS) # нужно для заполнения пропусков временного рядов

# Функции для обновления данных

source('R/functions/function_refresh_consumers_ie.R')
source('R/functions/function_refresh_ni.R')

refresh_consumers_ie() # Обновить ожидания домохозяйств
refresh_news_index() # обновить новостной индекс

start <- ymd('2015-01-01') # Начальный период df

# Объединение данных и заполнение пропусков

data <-
  # Объединение и все операции в одном пайплайне
  full_join(
    read_parquet("data_input/news_index.parquet") %>%
      filter(date >= start),
    read_parquet("data_input/household_expectations.parquet") %>%
      filter(date >= start),
    by = "date"
  ) %>%
  # на месте пропусков создаём NA
  complete(date = seq(min(date), max(date), by = "month")) %>%
  # Сортировка предотвращает ошибки
  arrange(date) %>%
  # Заполняем при помощи arima. Работает достаточно хорошо.
  mutate(
    across(
      -date,
      ~ na_kalman(., model = "auto.arima")
    )
  )

# Формируем итоговую таблицу

data_pt_4 <- 
  read_parquet('data_output/inflation_expectations.parquet') %>%
  # агрегирование на месячный уровень
  mutate(date = floor_date(date, unit = 'month')) %>%
  # Средние ожидания по месяцам
  reframe(ie = mean(ie, na.rm = T),
          .by = 'date') %>%
  # Из-за lj позже проверка на NA
  left_join(
    data %>% 
      select(date,
             ni = news_index,
             ie_fom = expected
             ),
    by = 'date'
  ) %>% 
  # сортировка - важно
  arrange(date) %>%
  # последняя дата - из файла по ожиданиям ФОМ. т.е. без наукаста переменных для последних периодов. На мой взгляд, важное дополнение. 
  filter(date <= (read_parquet("data_input/household_expectations.parquet") %>% pull(date) %>% max())) %>%
  # Для проверки на пропуски.
  complete(date = seq(min(date), max(date), by = "month"))

# Проверка NA

data_pt_4 %>% is.na %>% colSums()

data_pt_4 %>% tail()

# Сохранение данных для модели в Julia

data_pt_4 %>% 
  write_csv('Julia/ie_turing_model_data.csv')
