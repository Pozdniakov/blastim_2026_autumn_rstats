library(tidyverse)
penguins <- palmerpenguins::penguins %>%
  drop_na()
mnist_small <- read_csv("https://raw.githubusercontent.com/Pozdniakov/tidy_stats/master/data/mnist_small.csv")
penguins_pca <- penguins %>%
  select(bill_length_mm:body_mass_g) %>%
  prcomp(center = TRUE, scale. = TRUE)

class(penguins_pca)
str(penguins_pca)
penguins_pca$x
summary(penguins_pca)

penguins %>%
  select(bill_length_mm:body_mass_g) %>%
  cov()

penguins_pca$x
plot(penguins_pca$x[, 1:2], col = penguins$species)
plot(penguins_pca$x[, 3:4], col = penguins$species)

library(factoextra)
fviz_pca_ind(penguins_pca, axes = c(3, 4))
fviz_pca_ind(penguins_pca, 
             habillage = penguins$species)
options(ggrepel.max.overlaps = 10)
fviz_pca_ind(penguins_pca, 
             habillage = penguins$species,
             addEllipses = TRUE,
             repel = TRUE)

fviz_pca_var(penguins_pca)
fviz_pca_var(penguins_pca, axes = c(3, 4))

fviz_pca_biplot(penguins_pca,
                habillage = penguins$species,
                addEllipses = TRUE,
                label = "var",
                palette = "Dark2")

# Делаем PCA для данных iris (и рисуем биплот). Ставим +
# Делаем k-means для данных iris. Ставим ++
# Делаем иерархическую кластеризацию для данных iris. Ставим +++