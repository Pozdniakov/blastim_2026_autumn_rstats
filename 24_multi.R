library(tidyverse)
penguins <- palmerpenguins::penguins %>%
  drop_na()
mnist_small <- read_csv("https://raw.githubusercontent.com/Pozdniakov/tidy_stats/master/data/mnist_small.csv")
penguins_pca <- penguins %>%
  select(bill_length_mm:body_mass_g) %>%
  prcomp(center = TRUE, scale. = TRUE)

class(penguins_pca)
str(penguins_pca)
plot(penguins_pca)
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
                repel = TRUE,
                label = "var",
                palette = "Dark2",
                alpha.ind = .7,
                col.var = "black",
                labelsize = 4)

# Делаем PCA для данных iris (и рисуем биплот). Ставим +
# Делаем k-means для данных iris. Ставим ++
# Делаем иерархическую кластеризацию для данных iris. Ставим +++


# t-SNE -------------------------------------------------------------------

mnist_pca <- mnist_small %>%
  select(!label) %>%
  prcomp()

# mnist_small %>%
#   select(!label) %>%
#   select(where(function(x) !all(x == 0))) %>%
#   prcomp(center = TRUE, scale. = TRUE)
# 
# mnist_small %>%
#   select(!label) %>%
#   select(where(function(x) all(x == 0)))

options(scipen = 999)
summary(mnist_pca)

set.seed(42)
pca_df <- mnist_pca$x[, 1:2] %>%
  as_tibble() %>%
  bind_cols(label = mnist_small$label) %>%
  slice_sample(prop = .2)

ggplot(pca_df) +
  geom_text(aes(x = PC1, 
                y = PC2, 
                label = label, 
                colour = as.factor(label)),
            size = 5) +
  guides(colour = "none") +
  labs(title = "PCA for MNIST") +
  theme_minimal()

install.packages("Rtsne")
library(Rtsne)
mnist_tsne <- mnist_small %>%
  select(!label) %>%
  Rtsne(perplexity = 40,
        max_iter = 5000)

set.seed(42)
mnist_tsne <- mnist_tsne$Y %>%
  as_tibble() %>%
  rename(x = V1, y = V2) %>%
  bind_cols(label = mnist_small$label) %>%
  slice_sample(prop = .2)

ggplot(mnist_tsne) +
  geom_text(aes(x = x, 
                y = y, 
                label = label, 
                colour = as.factor(label)),
            size = 5) +
  guides(colour = "none") +
  labs(title = "t-SNE for MNIST") +
  theme_minimal()

#install.packages("uwot")
library(uwot)

mnist_umap <- mnist_small %>%
  select(!label) %>%
  umap(verbose = TRUE)

set.seed(42)
mnist_umap_clean <- mnist_umap %>%
  as_tibble() %>%
  rename(x = V1, y = V2) %>%
  bind_cols(label = mnist_small$label) %>%
  slice_sample(prop = .2)

ggplot(mnist_umap_clean) +
  geom_text(aes(x = x, 
                y = y, 
                label = label, 
                colour = as.factor(label)),
            size = 5) +
  guides(colour = "none") +
  labs(title = "UMAP for MNIST") +
  theme_minimal()

penguins_mds <- penguins %>%
  select(bill_length_mm:body_mass_g) %>%
  scale() %>% 
  dist() %>%
  cmdscale(k = 2)
penguins_mds %>%
  as_tibble() %>%
  rename(MDS1 = V1, MDS2 = V2) %>%
  ggplot() +
  geom_point(aes(x = MDS1, y = MDS2)) +
  coord_equal()
