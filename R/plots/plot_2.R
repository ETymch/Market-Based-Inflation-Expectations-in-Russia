# Окружение

library(tidyverse)
library(MARSS)
library(arrow)
library(sysfonts)
library(showtext)

showtext_auto()

font_add(family = 'Computer Modern',
         regular = 'fonts/cmunrm.otf')

# Загрузка данных

ie_full <- read_parquet('data_output/ie_full.parquet')

ie_y <- ie_full %>%
  arrange(date) %>%
  select(starts_with('ie')) %>%
  t()

# Модель

Z <- matrix(1, 5, 1)
A <- matrix(c("a1","a2","a3","a4","a5"), 5, 1)
B <- matrix('b')
U <- matrix(0)
Q <- matrix("q")
x0 <- matrix(mean(ie_y[,1], na.rm=TRUE))

model_1 <- MARSS(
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
  control = list(maxit = 1000)
)

model_2 <- MARSS(
  ie_y,
  model = list(
    Z = Z,
    A = A,
    B = B,
    U = U,
    R = 'diagonal and equal',
    Q = Q,
    x0 = x0
  ),
  control = list(maxit = 1000)
)

# Экспорт результатов

tibble(
  date = ie_full$date,
  `2` = model_1$states[1,],
  `1` = model_2$states[1,]) %>%
  pivot_longer(-date, 
               names_to = 'Спецификация') %>%
  ggplot(aes(x = date, y = value, color = `Спецификация`)) +
  geom_line() +
  scale_color_manual(values = c('#DB4B36', '#554C3E')) +
  scale_y_continuous(breaks = c(2, 4, 6, 8, 10)) +
  theme_minimal(base_family = 'Computer Modern', base_size = 14) +
  theme(panel.grid.major.x = element_blank(), # убираем ненужную разметку
        panel.grid.minor.x = element_blank(),
        panel.grid.minor.y = element_blank(),
        legend.position = 'bottom',
        #axis.title.x = element_blank(),
        #axis.title.y = element_blank(),
        strip.text = element_text(size = 15),
        legend.title = element_text(),
  ) +
  labs(y = 'Среднесрочные инфляционные\nожидания, %',
       x = NULL)

ggsave('figures/plot_2.svg')
  
