library(tidyverse)
library(arrow)
library(ggridges)
library(sysfonts)
library(showtext)

showtext_auto()

# Функция для ненасыщенности цвета на графике

desat <- function(cols, sat=0.5) {
  X <- diag(c(1, sat, 1)) %*% rgb2hsv(col2rgb(cols))
  hsv(X[1,], X[2,], X[3,])
}

font_add(family = 'Computer Modern',
         regular = 'fonts/cmunrm.otf')

# Данные

ie_alt <- read_parquet('data_output/ie_full.parquet') %>%
  select(date, starts_with('ie'))

ie_alt %>%  
  mutate(month = format(as.Date(date, '%Y-%m-%d'), '%Y-%m')) %>%
  select(-date) %>%
  filter(month >= '2021-06') %>%
  pivot_longer(-month) %>%
  mutate(name = factor(name, levels = colnames(ie_alt))) %>%
  mutate(name = gsub('ie_52001', '52001', name),
         name = gsub('ie_52002', '52002', name),
         name = gsub('ie_52003', '52003', name),
         name = gsub('ie_52004', '52004', name),
         name = gsub('ie_52005', '52005', name)) %>%
  ggplot(aes(x = value,
             y = as.factor(month),
             fill = name,
  )) +
  geom_density_ridges_gradient(scale = 2, rel_min_height = 0.01, color = 'white', alpha = 0.5) +
  scale_fill_manual(values = c('#DB4B36', desat('#DB4B36', 0.8), desat('#DB4B36', 0.6), desat('#DB4B36', 0.4), desat('#DB4B36', 0.2))) +
  theme_minimal() + 
  theme(legend.position = 'bottom',
        legend.title = element_blank(),
        #legend.title = element_text(size=25),
        legend.text = element_text(size = 35),
        text = element_text(size = 5, color = 'black', family = 'Computer Modern'),
        panel.grid.minor.x = element_blank(),
        axis.text.x = element_text(size = 35),
        axis.text.y = element_text(size = 35),
        axis.title.x = element_text(size = 35, family = 'Computer Modern'),
        axis.title.y = element_text(size = 35, family = 'Computer Modern'),
        plot.title = element_text(family = 'Computer Modern', 
                                  color = "black",
                                  size = 50, 
                                  face = "bold",
                                  hjust = 0.5,
                                  margin = margin(t = 24, b = 6)),
        plot.subtitle = element_text(family = 'Computer Modern', 
                                     color = "black",
                                     size = 41, 
                                     face = "plain",
                                     hjust = 0.5,
                                     margin = margin(t = 0, b = 0)),
        plot.caption = element_text(family = 'Computer Modern', 
                                    color = "black", 
                                    size = 20, 
                                    hjust = 0.5,
                                    margin = margin(t = 0, b = 24))) +
  labs(x = 'Ожидаемая средняя инфляция для 5 наборов ОФЗ', y = 'Месяц')

#title = 'Инфляционные Ожидания в России',
ggsave('figures/plot_1.png', dpi = 400, bg = 'white', height = 8, width = 6)

# Svg версия

ie_alt %>%  
  mutate(month = format(as.Date(date, '%Y-%m-%d'), '%Y-%m')) %>%
  select(-date) %>%
  filter(month >= '2021-06') %>%
  pivot_longer(-month) %>%
  mutate(name = factor(name, levels = colnames(ie_alt))) %>%
  mutate(name = gsub('ie_52001', '52001', name),
         name = gsub('ie_52002', '52002', name),
         name = gsub('ie_52003', '52003', name),
         name = gsub('ie_52004', '52004', name),
         name = gsub('ie_52005', '52005', name)) %>%
  ggplot(aes(x = value,
             y = as.factor(month),
             fill = name,
  )) +
  geom_density_ridges_gradient(scale = 2, rel_min_height = 0.01, color = 'white', alpha = 0.5) +
  scale_fill_manual(values = c('#DB4B36', desat('#DB4B36', 0.8), desat('#DB4B36', 0.6), desat('#DB4B36', 0.4), desat('#DB4B36', 0.2))) +
  theme_minimal() + 
  theme(legend.position = 'bottom',
        legend.title = element_blank(),
        legend.text = element_text(size = 11),
        text = element_text(size = 5, color = 'black', family = 'Computer Modern'),
        panel.grid.minor.x = element_blank(),
        axis.text.x = element_text(size = 11),
        axis.text.y = element_text(size = 11),
        axis.title.x = element_text(size = 11, family = 'Computer Modern'),
        axis.title.y = element_text(size = 11, family = 'Computer Modern'),
        plot.title = element_text(family = 'Computer Modern', 
                                  color = "black",
                                  size = 16, 
                                  face = "bold",
                                  hjust = 0.5,
                                  margin = margin(t = 24, b = 6)),
        plot.subtitle = element_text(family = 'Computer Modern', 
                                     color = "black",
                                     size = 14, 
                                     face = "plain",
                                     hjust = 0.5,
                                     margin = margin(t = 0, b = 0)),
        plot.caption = element_text(family = 'Computer Modern', 
                                    color = "black", 
                                    size = 10, 
                                    hjust = 0.5,
                                    margin = margin(t = 0, b = 24))) +
  labs(x = 'Ожидаемая средняя инфляция для 5 наборов ОФЗ', y = 'Месяц')

ggsave('figures/plot_1.svg', dpi = 400, bg = 'white', height = 8, width = 6)
