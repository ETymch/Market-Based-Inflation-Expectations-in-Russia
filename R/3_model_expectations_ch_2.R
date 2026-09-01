# Окружение

library(tidyverse)
library(MARSS)
library(arrow)

# Загрузка данных

ie_full <- read_parquet('data_output/ie_full.parquet')

ie_y <- ie_full %>%
  arrange(date) %>%
  # Стандартизация немного ускоряет сходимость, но не обязательна.
  #mutate(across(starts_with('ie'), ~ (.x - mean(.x, na.rm=TRUE)) / sd(.x, na.rm=TRUE))) %>%
  select(starts_with('ie')) %>%
  t()

# Модель

Z <- matrix(1, 5, 1)
A <- matrix(c("a1","a2","a3","a4","a5"), 5, 1)
B <- matrix('b')
U <- matrix(0)
Q <- matrix("q")
x0 <- matrix(mean(ie_y[,1], na.rm=TRUE))

model <- MARSS(
  ie_y,
  model = list(
    Z = Z,
    A = A,
    B = B,
    U = U,
    R = 'diagonal and unequal',
    Q = Q,
    x0 = x0
  ),
  control = list(maxit = 1500)
)

res <- MARSSresiduals(model)

# Экспорт результатов

tibble(
  date = ie_full$date,
  ie = model$states[1,],
  state_residuals = res$state.residuals[1,]
) %>%
  write_parquet('data_output/inflation_expectations.parquet')
