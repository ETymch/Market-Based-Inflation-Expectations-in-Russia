# Функция объединяет csv файлы в директории в единый ряд

ofz_table <- function(folder_name, base_path = "") {
  
  td <-today()

  files <- list.files(folder_name)

  data_list <- lapply(files, function(file) {
    read.csv(
      file.path(folder_name, file),
      skip = 1,
      fileEncoding = "latin1",
      sep = ";"
    ) %>%
      select(TRADEDATE, YIELDCLOSE, YIELDATWAP, NUMTRADES, VALUE, WAPRICE, DURATION) # Выбираем только нужное
  })
  
  # Создание df
  combined_df <- do.call(rbind.data.frame, data_list) %>%
    mutate(
      TRADEDATE = as.Date(TRADEDATE),
      yield = if_else(is.na(YIELDATWAP) | YIELDATWAP == 0, YIELDCLOSE, YIELDATWAP)
    ) %>%
    filter(TRADEDATE < td) %>%
    arrange(TRADEDATE) %>%
    select(date = TRADEDATE, yield, numtrades = NUMTRADES, value = VALUE, price = WAPRICE, duration = DURATION)
  
  return(combined_df)
}
