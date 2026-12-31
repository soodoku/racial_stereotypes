library(ggplot2)
shares <- read.csv("tabs/table3.csv")
shares$trait <- ifelse(shares$trait == "work", "Hardworking", "Intelligent")
shares$item <- factor(shares$item,
  levels = c("lower", "equal", "higher"),
  labels = c("Black people higher", "Equal ratings", "White people higher")
)
plot_data <- rbind(
  transform(shares, wave = "Private, before election", value = acasi),
  transform(shares, wave = "Oral, after election", value = oral)
)
p <- ggplot(plot_data, aes(value, item, color = wave)) +
  geom_segment(
    data = shares, aes(x = oral, xend = acasi, y = item, yend = item),
    inherit.aes = FALSE, color = "grey75", linewidth = 1.3
  ) +
  geom_point(size = 3.1) +
  facet_wrap(~trait, ncol = 1) +
  scale_color_manual(values = c("#B64722", "#11647A")) +
  scale_x_continuous(limits = c(0, 60), breaks = seq(0, 60, 10), labels = function(x) paste0(x, "%")) +
  labs(
    title = "Equal ratings were more common after the election",
    subtitle = "Share of non-Hispanic White respondents by how they rated the two groups",
    x = NULL, y = NULL, color = NULL,
    caption = "2008 ANES  |  Weighted pairs  |  Hardworking n = 991, intelligent n = 994"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "top", legend.justification = "left", panel.grid.minor = element_blank(),
    panel.grid.major.y = element_blank(), strip.text = element_text(hjust = 0, face = "bold"),
    plot.title = element_text(face = "bold"), plot.title.position = "plot",
    plot.margin = margin(15, 18, 12, 15)
  )
dir.create("figs", showWarnings = FALSE)
ggsave("figs/ratings.png", p, width = 8.5, height = 5.2, dpi = 150, bg = "white")
