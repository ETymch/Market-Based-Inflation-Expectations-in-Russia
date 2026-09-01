library(tidyverse)
library(arrow)
library(ggridges)
library(sysfonts)
library(showtext)

showtext_auto()

font_add(family = 'Computer Modern',
         regular = 'fonts/cmunrm.otf')

data_input <- read_csv('Julia/ie_turing_model_data.csv')

anchor_table <- 
  read_parquet('Julia/model_anchor_output.parquet') %>%
  select(iteration, chain, starts_with('lr')) %>%
  pivot_longer(starts_with('lr')) %>%
  mutate(period_id = str_replace_all(name, "lr\\[|\\]", "") %>% as.integer) %>%
  left_join(
    tibble(
      period_id = seq_along(data_input$date),
      period = data_input$date
      ),
    by = 'period_id'
  ) %>%
  select(chain, iteration, period, anchor = value)

ggplot(anchor_table %>% filter(period > as_date('2021-01-01')),
       aes(x = anchor, y = factor(period), group = period)) +
  geom_density_ridges(
    scale = 2,        # increases vertical spacing
    rel_min_height = 0.02,
    alpha = 0.7,
    size = 0.1
  ) +
  theme_minimal(base_family = 'Computer Modern') +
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
  labs(x = "Якорь инфляционных ожиданий финансового рынка", y = NULL)

ggsave('figures/plot_6.svg', dpi = 400, bg = 'white', height = 8, width = 6)
