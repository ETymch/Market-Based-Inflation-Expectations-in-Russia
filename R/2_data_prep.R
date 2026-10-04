# Окружение

library(tidyverse)
library(slider)
library(arrow)

source('R/functions/function_ofz_table.R')
source('R/functions/function_make_ie.R')

# Загрузка данных

ofz_26211 <- ofz_table('data_input/data_daily/26211') %>% filter(date >= ymd('2013-07-26'), date < ymd('2023-01-23'))
ofz_26215 <- ofz_table('data_input/data_daily/26215') %>% filter(date >= ymd('2014-06-02'), date < ymd('2023-08-10'))
ofz_26219 <- ofz_table('data_input/data_daily/26219') %>% filter(date <= ymd('2026-08-30'))
ofz_26224 <- ofz_table('data_input/data_daily/26224')
ofz_26228 <- ofz_table('data_input/data_daily/26228') 
ofz_26232 <- ofz_table('data_input/data_daily/26232')
ofz_26235 <- ofz_table('data_input/data_daily/26235')
ofz_26239 <- ofz_table('data_input/data_daily/26239')
ofz_26241 <- ofz_table('data_input/data_daily/26241')
ofz_26244 <- ofz_table('data_input/data_daily/26244')
ofz_52001 <- ofz_table('data_input/data_daily/52001') %>% filter(date < ymd('2023-08-10'))
ofz_52002 <- ofz_table('data_input/data_daily/52002')
ofz_52003 <- ofz_table('data_input/data_daily/52003')
ofz_52004 <- ofz_table('data_input/data_daily/52004') %>% filter(date >= ymd('2021-10-13'))
ofz_52005 <- ofz_table('data_input/data_daily/52005') %>% filter(date >= ymd('2023-03-16'))

# Ожидания для разных наборов ОФЗ

tab_52001 <- 
  make_ie(ofz_nom = ofz_26215,
        ofz_inf = ofz_52001,
        ofz_on_the_run = ofz_26219,
        ofz_off_the_run =  ofz_26211)

tab_52002 <- 
  make_ie(ofz_nom = ofz_26232,
          ofz_inf = ofz_52002,
          ofz_on_the_run = ofz_26224,
          ofz_off_the_run = ofz_26219
          )

tab_52003 <- 
  make_ie(ofz_nom = ofz_26228,
          ofz_inf = ofz_52003,
          ofz_on_the_run = ofz_26235,
          ofz_off_the_run = ofz_26224
          )

tab_52004 <- 
  make_ie(ofz_nom = ofz_26239,
          ofz_inf = ofz_52004,
          ofz_on_the_run = ofz_26241,
          ofz_off_the_run = ofz_26235
          )

tab_52005 <-
  make_ie(ofz_nom = ofz_26241,
          ofz_inf = ofz_52005,
          ofz_on_the_run = ofz_26244,
          ofz_off_the_run = ofz_26239
          )

# Чтобы не засорять память:

rm(ofz_26211, ofz_26215, ofz_26219, ofz_26224,
   ofz_26228, ofz_26232, ofz_26235, ofz_26239,
   ofz_26241, ofz_26244, ofz_52001, ofz_52002,
   ofz_52003, ofz_52004, ofz_52005)

# Теперь нужно сделать full join

ie_full <-  
  reduce(
  imap(
    mget(paste0("tab_", 52001:52005)),
    \(df, nm) rename_with(df, \(x) paste0(x, "_", sub("tab_", "", nm)), -date)
  ),
  full_join,
  by = "date"
)

ie_full %>%
  write_parquet('data_output/ie_full.parquet')

# Визуализация

ie_full %>%
  select(date, starts_with('ie')) %>%
  pivot_longer(starts_with('ie')) %>%
  ggplot(aes(x = date, y = value, color = name)) +
    geom_line()
