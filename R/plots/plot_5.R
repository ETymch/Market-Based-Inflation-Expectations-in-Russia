library(tidyverse)
library(sysfonts)
library(showtext)

showtext_auto()

font_add(family = 'Computer Modern',
         regular = 'fonts/cmunrm.otf')

read_csv('Julia/model_anchor_output_mon.csv') %>%
  select(date,
         ie = expectations_input,
         anchor = ie_anchor
  ) %>%
  pivot_longer(c(ie, anchor)) %>%
  mutate(name = ifelse(name == 'ie', 'ИО финансового рынка', name)) %>%
  mutate(name = ifelse(name == 'anchor', 'Долгосрочный якорь', name)) %>%
  mutate(date = as_date(date)) %>%
  ggplot(aes(x = as.Date(date), color = name, y = value)) +
  geom_point() +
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
        legend.title = element_blank(),
  ) +
  labs(y = 'Ожидания, %',
       x = 'Год')

ggsave('figures/plot_5.svg')