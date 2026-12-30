# Figure 1: use newly exported Stata event-study estimates.
# Install readxl, ggplot2 and lubridate once, if not already available.

# Packages
library(readxl)
library(ggplot2)
library(lubridate)

df <- read_excel("Figure_data.xlsx",
  skip = 1, col_names = c("term", "estimate", "se", "t", "p", "ci_low", "ci_high"))
stopifnot(identical(as.character(df$term), as.character(archived$term)))

# Convert Stata/Word minus signs and numeric text to numeric values
to_num <- function(x) {
  x <- as.character(x)
  x <- gsub("‐|–|—|−", "-", x)
  x <- gsub(",", ".", x)
  as.numeric(trimws(x))
}

# Prepare data
df$term <- trimws(as.character(df$term))

df$estimate <- to_num(df$estimate)
df$ci_low   <- to_num(df$ci_low)
df$ci_high  <- to_num(df$ci_high)

# Keep only lead/lag estimates
df <- df[grepl("^_lead|^_lag", df$term), ]

# Relative time:
# _lead26 = -26, ..., _lead2 = -2
# _lag0 = 0, ..., _lag21 = 21
df$rel_time <- ifelse(
  grepl("^_lead", df$term),
  -as.numeric(gsub("_lead", "", df$term)),
  as.numeric(gsub("_lag", "", df$term))
)

# March 2023 is the first treated month
df$date <- as.Date("2023-03-01") %m+% months(df$rel_time)

# Sort data
df <- df[order(df$date), ]

# X-axis breaks every 2 months
x_breaks <- seq(
  from = min(df$date, na.rm = TRUE),
  to   = max(df$date, na.rm = TRUE),
  by   = "2 months"
)

x_labels <- paste0(
  month.abb[as.integer(format(x_breaks, "%m"))],
  "\n",
  format(x_breaks, "%Y")
)

# Y-axis breaks every 50 units
y_min <- floor(min(df$ci_low, na.rm = TRUE) / 50) * 50
y_max <- ceiling(max(df$ci_high, na.rm = TRUE) / 50) * 50
y_breaks <- seq(y_min, y_max, by = 50)

# February 2023 is the omitted reference month: its value is
# normalised to zero, not estimated. March 2023 is the first affected month.
reference <- data.frame(date = as.Date("2023-02-01"), estimate = 0)
first_affected <- as.Date("2023-03-01")

# Plot
p <- ggplot(df, aes(x = date, y = estimate)) +
  geom_hline(
    yintercept = 0,
    linetype = "dashed",
    linewidth = 0.4
  ) +
  geom_vline(
    xintercept = first_affected,
    linetype = "dashed",
    linewidth = 0.5
  ) +
  geom_errorbar(
    aes(ymin = ci_low, ymax = ci_high),
    width = 10,
    linewidth = 0.35
  ) +
  geom_point(size = 2) +
  geom_point(
    data = reference,
    aes(x = date, y = estimate),
    inherit.aes = FALSE,
    shape = 21,
    fill = "white",
    colour = "black",
    size = 2.6,
    stroke = 0.7
  ) +
  scale_x_date(
    breaks = x_breaks,
    labels = x_labels,
    expand = expansion(mult = c(0.02, 0.02))
  ) +
  scale_y_continuous(
    breaks = y_breaks,
    limits = c(y_min, y_max),
    expand = expansion(mult = c(0, 0))
  ) +
  labs(
    x = NULL,
    y = NULL,
    title = NULL
  ) +
  theme_classic(base_size = 11) +
  theme(
    panel.background = element_rect(fill = "white", colour = NA),
    plot.background = element_rect(fill = "white", colour = NA),
    axis.text.x = element_text(size = 7.5),
    axis.text.y = element_text(size = 7.5),
    axis.line = element_line(linewidth = 0.4),
    axis.ticks = element_line(linewidth = 0.4),
    plot.margin = margin(6, 6, 6, 6)
  )

# Display plot
print(p)

# Export as TIFF for journal submission
ggsave(
  filename = "Figure_waiting_list_exits.tiff",
  plot = p,
  width = 7,
  height = 4.5,
  units = "in",
  dpi = 600,
  compression = "lzw",
  bg = "white"
)

# Optional PNG version for checking
ggsave(
  filename = "Figure_waiting_list_exits.png",
  plot = p,
  width = 7,
  height = 4.5,
  units = "in",
  dpi = 300,
  bg = "white"
)
