# 1. Cargar las librerías necesarias
library(ggplot2)

library(readxl)
DF <- read_excel("Figura_S2_recalculated.xlsx")
archived <- read_excel("../reference/diagnostics/Figura_S2.xlsx")
DF$Fecha <- as.Date(DF$Fecha)
archived$Fecha <- as.Date(archived$Fecha)
key <- function(x) order(x$Fecha, x$Serie)
a <- DF[key(DF), ]; b <- archived[key(archived), ]
stopifnot(nrow(a) == 96L, nrow(b) == 96L,
          identical(a$Fecha, b$Fecha), identical(a$Serie, b$Serie),
          max(abs(a$Valor-b$Valor)) < 0.051)
DF$Fecha <- as.Date(DF$Fecha)

# Definir la fecha exacta de la intervención
fecha_intervencion <- as.Date("2023-03-01")

# Generar el gráfico
p <- ggplot(DF, aes(x = Fecha, y = Valor, color = Serie, linetype = Serie)) +
  geom_line(linewidth = 1) +
  geom_point(size = 1.8) +
  
  # Línea vertical en marzo de 2023
  geom_vline(
    xintercept = fecha_intervencion, 
    linetype = "dashed", 
    color = "black", 
    linewidth = 0.8
  ) +
  
  # Etiqueta "Intervención" junto a la línea vertical
  annotate(
    "text",
    x = fecha_intervencion,
    y = max(DF$Valor), # La ubica en la parte superior del gráfico
    label = "March 2023",
    size = 7.5,
    hjust = -0.5,            # Desplaza el texto ligeramente a la derecha de la línea
    vjust = 1,               # Alinea el texto hacia abajo respecto al punto máximo
    color = "black"
      ) +
  
  # Eje X cada 3 meses
  scale_x_date(
    breaks = seq(as.Date("2021-03-01"), as.Date("2024-12-01"), by = "5 months"),
    date_labels = "%b %Y"
  ) +
  
  # Eje Y de 50 en 50 (calculado automáticamente según tus datos)
  scale_y_continuous(
    breaks = seq(
      floor(min(DF$Valor) / 50) * 50, 
      ceiling(max(DF$Valor) / 50) * 50, 
      by = 50
    )
  ) +
  
  scale_color_manual(values = c("Control providers" = "#1f77b4", "Hospital treated" = "#d62728"), labels = c("Control providers", "Treated hospital")) +
  scale_linetype_manual(values = c("Control providers" = "solid", "Hospital treated" = "dashed"), labels = c("Control providers", "Treated hospital")) +
  labs(
    title = "",
    subtitle = "",
    x = "",
    y = "Mean monthly exits",
    color = "Serie",
    linetype = "Serie"
  ) +
  theme_minimal() +
  theme(legend.title=element_blank(),
        axis.title=element_text(size=20),
        axis.text.y=element_text(size=15),
        legend.text=element_text(size=20),
    axis.text.x = element_text(angle = 0, hjust = 0.5, size = 15),
    legend.position = "top"
  )

# Display and export the original plotting specification.
print(p)
ggsave("Figure_S2.png", plot = p, width = 12, height = 6,
       units = "in", dpi = 300, bg = "white")
ggsave("Figure_S2.tiff", plot = p, width = 12, height = 6,
       units = "in", dpi = 600, compression = "lzw", bg = "white")
