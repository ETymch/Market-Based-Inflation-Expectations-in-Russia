library(rvest)
library(tidyverse)
library(httr2)
library(fs)
library(xml2)
library(arrow)

refresh_consumers_ie <- function(){
  
  dir_ls('data_input/consumers_ie/') %>%
    file_delete()

  Sys.setlocale('LC_TIME', 'ru_RU.UTF-8') # для формата дат
  
  page <- read_html(
    'https://www.cbr.ru/analytics/dkp/inflationary_expectations/'
  )
  
  months <- c(
    'Январь', 'Февраль', 'Март', 'Апрель',
    'Май', 'Июнь', 'Июль', 'Август',
    'Сентябрь', 'Октябрь', 'Ноябрь', 'Декабрь'
  )
  
  format_month <- function(date) {
    paste(months[month(date)], year(date), 'года')
  }
  
  this_mon <- format_month(today())
  last_mon <- format_month(today() %m-% months(1))
  
  #this_mon <- today() %>% format('%B %Y')
  #last_mon <- today() %m-% months(1) %>% format('%B %Y')
  
  all_links <- 
    tibble(
      text = page %>% html_elements('a') %>% html_text2(),
      href = page %>% html_elements('a') %>% html_attr('href')
    )
  
  links <- all_links %>%
    filter(str_detect(text, this_mon),
           str_detect(href, '.xlsx'))
    
  if (nrow(links) == 0){
    links <- 
      tibble(
        text = page %>% html_elements('a') %>% html_text2(),
        href = page %>% html_elements('a') %>% html_attr('href')
      ) %>%
      filter(str_detect(text, last_mon),
             str_detect(href, '.xlsx')
             )
  }
    
  xlsx_url <- 
    paste0('https://www.cbr.ru', links$href)
  
  outfile <- file.path(
    'data_input/consumers_ie',
    basename(xlsx_url)
  )
  
  request(xlsx_url) %>%
    req_perform() %>%
    resp_body_raw() %>%
    writeBin(outfile)
  
  read_excel(paste0('data_input/consumers_ie/', list.files('data_input/consumers_ie/')[1]),
             sheet = 'Данные за все годы',
             skip = 1) %>%
    filter(`...1` %in% c('наблюдаемая инфляция (в %)', 'ожидаемая инфляция (в %)')) %>% 
    # Добавил для робастности, далее в файле есть ещё одна строка с ожидаемой инфляцией.
    slice(1:2) %>%
    pivot_longer(-`...1`,
                 names_to = 'date',
                 values_to = 'value') %>%
    mutate(
      date = as_date(as.numeric(date), origin = "1899-12-30")
    ) %>%
    mutate(
      name = if_else(`...1` == 'наблюдаемая инфляция (в %)', 'observed', 'expected')
    ) %>%
    select(name, date, value) %>%
    pivot_wider(values_from = value,
                names_from = name) %>%
    write_parquet('data_input/household_expectations.parquet')
}
