library(tidyverse)
library(httr2)
library(readxl)
library(arrow)

refresh_news_index <- function() {
  
  dir_create("data_input/news_index")
  dir_ls("data_input/news_index") %>%
    file_delete()
  
  xlsx_url <- "https://www.cbr.ru/Content/Document/File/108631/news_index_new.xlsx"
  
  outfile <- file.path(
    "data_input/news_index",
    basename(xlsx_url)
  )
  
  request(xlsx_url) %>%
    req_perform() %>%
    resp_body_raw() %>%
    writeBin(outfile)
  
  read_excel(
    outfile,
    sheet = "final_news_index"
  ) %>%
    set_names(c("date", "news_index", "lower", "upper", "ma_12m")) %>%
    mutate(date = as.Date(date)) %>%
    write_parquet("data_input/news_index.parquet")
}