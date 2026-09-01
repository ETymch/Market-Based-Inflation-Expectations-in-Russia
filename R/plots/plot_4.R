library(tidyverse)
library(showtext)
library(sysfonts)
library(patchwork)

showtext_auto()

font_add(family = 'Computer Modern',
         regular = 'fonts/cmunrm.otf')

plot_data <- 
  read_csv('Julia/model_anchor_output_mon.csv') %>%
  select(date,
         deviation,
         horizon_H
  )

pl_dev <-
  plot_data %>%
  ggplot(aes(x = date, y = deviation)) +
  geom_line(color = '#DB4B36') +
  theme_minimal(base_family = 'Computer Modern', base_size = 12) +
  theme(panel.grid.major.x = element_blank(), # убираем ненужную разметку
        panel.grid.minor.x = element_blank(),
        panel.grid.minor.y = element_blank(),
        legend.position = 'bottom',
        strip.text = element_text(size = 12),
        legend.title = element_blank(),
        axis.text.x = element_blank()
  ) +
  labs(y = 'Отклонение ожиданий\nот якоря, %',
       x = NULL)

pl_H <-
  plot_data %>%
  ggplot(aes(x = date, y = horizon_H)) +
  geom_line(color = '#554C3E') +
  theme_minimal(base_family = 'Computer Modern', base_size = 12) +
  theme(panel.grid.major.x = element_blank(), # убираем ненужную разметку
        panel.grid.minor.x = element_blank(),
        panel.grid.minor.y = element_blank(),
        legend.position = 'bottom',
        strip.text = element_text(size = 12),
        legend.title = element_blank(),
        axis.title.x = element_blank()
  ) +
  labs(y = 'Горизонт ожиданий,\nH, мес')

pl_dev / pl_H

ggsave('figures/plot_4.svg')
