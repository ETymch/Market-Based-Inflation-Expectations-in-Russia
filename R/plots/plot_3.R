library(tidyverse)
library(arrow)
library(showtext)
library(sysfonts)

showtext_auto()

font_add(family = 'Computer Modern',
         regular = 'fonts/cmunrm.otf')

read_parquet('data_output/inflation_expectations.parquet') %>%
  ggplot(aes(x = date, y = state_residuals)) +
  geom_point(color = '#554C3E',
             fill = 'transparent',
             alpha = 1,
             shape = 21) +
  theme_minimal(base_family = 'Computer Modern', base_size = 14) +
  theme(legend.position = 'bottom',
        panel.grid.minor = element_blank(),
        panel.grid.major.x = element_blank(),
        plot.margin = margin(b = 0, t = 10, l = 5, r = 5)
  ) +
  labs(x = NULL, y = "Ошибки в уравнении состояний")

ggsave('figures/plot_3.svg')