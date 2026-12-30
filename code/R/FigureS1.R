# Figure S1. Conceptual framework linking hospital cybersecurity disruption,
# clinical interdependencies, and waiting-list indicators.
# Base R grid graphics, using the original layout, font and colour palette.
# For exact typography, install the supplied DejaVu Sans and DejaVu Sans Bold
# fonts (FigureS1_fonts/) before running if they are not already installed.

library(grid)

# Original dimensions in inches and colours
width_in  <- 7.94
height_in <- 6.323
font <- "DejaVu Sans"

ink      <- "#263442"
blue     <- "#286080"
light    <- "#EAF3F8"
gray     <- "#F4F4F4"
incident <- "#F7E9DC"

# Drawing functions (coordinates are in the original 8 x 6.35 design space)
box <- function(x, y, w, h, text, fill = gray, border = ink,
                bold = FALSE, size = 11) {
  grid.roundrect(
    x = unit(x + w / 2, "native"),
    y = unit(y + h / 2, "native"),
    width  = unit(w + 0.07, "native"),
    height = unit(h + 0.07, "native"),
    r = unit(0.0882, "inches"),
    gp = gpar(fill = fill, col = border, lwd = 1.8)
  )
  grid.text(
    text,
    x = unit(x + w / 2, "native"),
    y = unit(y + h / 2, "native"),
    gp = gpar(col = ink, fontfamily = font, fontsize = size,
              fontface = if (bold) "bold" else "plain",
              lineheight = 1.17)
  )
}

link <- function(x1, y1, x2, y2, solid = FALSE, both = FALSE) {
  grid.segments(
    x0 = unit(x1, "native"), y0 = unit(y1, "native"),
    x1 = unit(x2, "native"), y1 = unit(y2, "native"),
    arrow = grid::arrow(angle = 29, length = unit(0.10, "inches"),
                        ends = if (both) "both" else "last",
                        type = "closed"),
    gp = gpar(col = ink, fill = ink, lwd = 1.8,
              lty = if (solid) "solid" else "42",
              lineend = "butt", linejoin = "mitre")
  )
}

draw_figure <- function() {
  grid.newpage()
  pushViewport(viewport(
    width = unit(7.84, "inches"),
    height = unit(6.223, "inches"),
    xscale = c(0, 8), yscale = c(0, 6.35),
    gp = gpar(fontfamily = font)
  ))

  # ---------------------------------------------------------
  # Arrows: draw behind the boxes
  # ---------------------------------------------------------

  # Solid arrow: documented disruption
  link(2.72, 5.79, 3.06, 5.79, solid = TRUE)

  # Hypothesised relationships: dashed arrows
  link(5.42, 5.46, 4.65, 4.90)
  link(1.68, 4.50, 2.01, 4.50, both = TRUE)
  link(6.18, 4.50, 6.51, 4.50, both = TRUE)

  # Clinical pathways
  link(1.38, 3.18, 1.72, 3.18)
  link(3.41, 3.10, 3.71, 3.10)
  link(5.40, 3.10, 5.75, 3.10)

  # Links through shared clinical capacity
  link(2.55, 4.09, 2.56, 3.54)
  link(4.50, 4.09, 4.55, 3.54)
  link(5.85, 4.09, 6.78, 3.54)

  # Possible further care
  link(2.56, 2.65, 2.79, 2.16, both = TRUE)
  link(4.55, 2.65, 4.55, 2.16)

  # ---------------------------------------------------------
  # Boxes and labels
  # ---------------------------------------------------------

  # Documented incident
  box(0.18, 5.48, 2.52, 0.62, "Ransomware attack",
      fill = incident, bold = TRUE, size = 11)
  box(3.08, 5.48, 4.70, 0.62, "Information-system disruption",
      fill = incident, bold = TRUE, size = 11)

  # Shared capacity and other services
  box(0.18, 4.11, 1.48, 0.77, "Emergency /\ninpatient care",
      size = 9.6)
  box(2.03, 4.11, 4.13, 0.77,
      "Shared clinical capacity\nStaff, equipment, beds, theatres\nand scheduling",
      size = 10.4)
  box(6.53, 4.11, 1.25, 0.77, "Other\nproviders", size = 9.6)

  # Three measured care domains
  box(0.18, 3.00, 1.18, 0.63, "External\nreferrals", size = 9.5)
  box(1.74, 2.67, 1.65, 0.85, "First outpatient\nconsultations",
      fill = light, border = blue, bold = TRUE, size = 10.8)
  box(3.73, 2.67, 1.65, 0.85, "Diagnostic\ntests",
      fill = light, border = blue, bold = TRUE, size = 10.8)
  box(5.77, 2.67, 2.01, 0.85, "Elective surgery",
      fill = light, border = blue, bold = TRUE, size = 10.8)

  box(2.40, 1.56, 3.37, 0.57,
      "Follow-up consultations / further care", size = 10)

  # Outcomes measured in all three domains; not a causal pathway
  box(0.18, 0.48, 7.60, 0.72,
      "Measured in each blue care domain\nMonthly exits \u2022 patients waiting \u2022 mean elapsed waiting time",
      fill = light, border = blue, size = 10.8)

  # Legend
  link(0.22, 0.19, 0.70, 0.19, solid = TRUE)
  grid.text("Documented disruption",
            x = unit(0.80, "native"), y = unit(0.19, "native"),
            just = "left", gp = gpar(col = ink, fontsize = 9.3,
                                     fontfamily = font))
  link(3.75, 0.19, 4.23, 0.19)
  grid.text("Hypothesised link (not estimated)",
            x = unit(4.33, "native"), y = unit(0.19, "native"),
            just = "left", gp = gpar(col = ink, fontsize = 9.3,
                                     fontfamily = font))

  popViewport()
}

# ---------------------------------------------------------
# Export the figure (same dimensions and resolution as the original)
# Cairo uses system-installed font families.
# ---------------------------------------------------------

if (!capabilities("cairo")) {
  stop("Cairo graphics are required for the specified font and PDF export.")
}

png("Figure_S1.png", width = width_in, height = height_in,
    units = "in", res = 450, type = "cairo", bg = "white")
draw_figure()
dev.off()

cairo_pdf("Figure_S1.pdf", width = width_in, height = height_in,
          family = font, bg = "white", onefile = FALSE)
draw_figure()
dev.off()

# Display the figure when run interactively
if (interactive()) draw_figure()
