library(tidyverse)
penguins <- palmerpenguins::penguins %>%
  drop_na()

penguins %>%
  select(bill_length_mm:body_mass_g) %>%
  plot(col = penguins$species)

?kmeans
set.seed(42)
penguins_3means <- penguins %>%
  select(bill_length_mm:body_mass_g) %>%
  scale() %>%
  kmeans(3, iter.max = 100)

penguins_3means
class(penguins_3means)
str(penguins_3means)
penguins$cluster <- penguins_3means$cluster

penguins %>%
  select(bill_length_mm:body_mass_g) %>%
  plot(col = penguins$cluster)

table(penguins$species, penguins$cluster)

iris

#install.packages("factoextra")
library(factoextra)
penguins_scaled <- penguins %>%
  select(bill_length_mm:body_mass_g) %>%
  scale() 
fviz_cluster(penguins_3means, data = penguins_scaled, choose.vars = c(2, 3))

set.seed(42)
penguins_scaled %>%
  fviz_nbclust(kmeans, method = "wss", iter.max = 200, nstart = 10)

penguins_scaled %>%
  fviz_nbclust(kmeans, method = "silhouette", iter.max = 200, nstart = 10)

penguins_scaled %>%
  fviz_nbclust(kmeans, method = "gap_stat")

mtcars %>%
  scale() %>%
  dist(method = "manhattan")

mtcars_hclust <- mtcars %>%
  scale() %>%
  dist() %>%
  hclust()

class(mtcars_hclust)
str(mtcars_hclust)
plot(mtcars_hclust)
cutree(mtcars_hclust, k = 3)

mtcars %>%
  scale() %>%
  t() %>%
  dist() %>%
  hclust() %>%
  plot()

library(pheatmap)
pheatmap(mtcars, scale = "column")
