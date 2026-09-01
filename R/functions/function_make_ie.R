# Эта функция забирает данные по 4 облигациям в наборе
# Для них считается beir, премия за разницу в ликвидности и инфляционный риск


make_ie <- function(ofz_nom, # номинальная ОФЗ
                    ofz_inf, # Инфляционная ОФЗ
                    ofz_on_the_run, # Более новая ОФЗ ПД
                    ofz_off_the_run # Более старая ОФЗ ПД
){
  # Даты начала и окончания
  date_end <- min(max(ofz_nom$date), max(ofz_inf$date), max(ofz_on_the_run$date), max(ofz_off_the_run$date))
  date_start <- max(min(ofz_nom$date), min(ofz_inf$date), min(ofz_on_the_run$date), min(ofz_off_the_run$date))
  
  # Объединение данных по пересечению дат в паре
  inner_join(
    ofz_nom,
    ofz_inf,
    by = 'date'
  ) %>%
    mutate(beir = yield.x - yield.y) %>%
    select(date, beir) %>%
    # Премия за ликвидность
    left_join(
      inner_join(ofz_on_the_run, ofz_off_the_run, by = 'date') %>%
        mutate(lp = yield.x - yield.y) %>%
        select(date, lp),
      by = 'date'
    ) %>%
    # beir и премия за риск
    mutate(
      beir_plus_lp = beir + lp, # Важно скорректировтаь bei на ликвидность прежде чем строить оценки премии за инфляционный риск.
      up = slide_dbl( # премия за инфляционный риск считается 10-дневным (9+1) окном
        beir_plus_lp,
        sd,
        .before = 9,
        .complete = T
      ),
      ie = beir_plus_lp - up
    ) %>%
    filter(date %>% between(date_start, date_end)) %>%
    drop_na()
}
