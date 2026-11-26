library(tidyverse)
diet <- readr::read_csv("https://raw.githubusercontent.com/Pozdniakov/tidy_stats/master/data/stcp-Rdataset-Diet.csv")
diet <- diet %>%
  mutate(weight.loss = weight6weeks - pre.weight,
         Dietf = factor(Diet, labels = LETTERS[1:3]),
         Person = factor(Person),
         gender = factor(gender, labels = c("female", "male"))) %>%
  drop_na()

# One-Way ANOVA -----------------------------------------------------------


aov_model <- aov(weight.loss ~ Dietf, data = diet)
aov_model
summary(aov_model)

# ANOVA как частный случай множественной регрессии ------------------------

lm(weight.loss ~ Dietf, data = diet) %>% summary()

# Post-hoc tests ----------------------------------------------------------


pairwise.t.test(diet$weight.loss, diet$Dietf, 
                p.adjust.method = "bonferroni") 
TukeyHSD(aov_model)
#{multcomp}, {emmeans}
pairwise.t.test(diet$weight.loss, diet$Dietf, 
                p.adjust.method = "none", pool.sd = FALSE) 

diet %>%
  group_by(Dietf) %>%
  summarise(mean(weight.loss))

# Допущения АНОВЫ ---------------------------------------------------------

residuals(aov_model)
#hist(diet$weight.loss)
hist(residuals(aov_model))
hist(rnorm(length(residuals(aov_model))))
qqnorm(residuals(aov_model))
qqnorm(rnorm(length(residuals(aov_model))))

diet <- diet %>%
  mutate(residuals = residuals(aov_model))

ggplot(data = diet) +
  geom_point(aes(x = Dietf, y = residuals),
             position = position_jitter(width = .1, height = 0),
             alpha = 08, size = 2)
diet %>%
  group_by(Dietf) %>%
  summarise(mean = mean(weight.loss),
            sd = sd(weight.loss))

?car::leveneTest
car::leveneTest(weight.loss ~ Dietf, data = diet)


# Factorial ANOVA ---------------------------------------------------------

diet_gender <- diet %>%
  group_by(Dietf, gender) %>%
  summarise(m = mean(weight.loss), se = sd(weight.loss)/sqrt(n()))
position = position_dodge(width = 0.1)
diet_gender %>%
  ggplot(aes(x = Dietf, y = m, colour = gender)) +
  geom_line(position = position, aes(group = gender)) + 
  geom_pointrange(aes(ymin = m - se, ymax = m + se),
                  position = position)

aov(weight.loss ~ Dietf + gender + Dietf:gender, 
    data = diet) %>%
  summary()

aov(weight.loss ~ Dietf * gender, 
    data = diet) %>%
  summary()

diet %>%
  mutate(id = row_number())
install.packages("ez") #afex as alternative
library(ez)
ezANOVA(data = diet, dv = weight.loss, wid = Person, 
        between = .(Dietf, gender) )

ezANOVA(data = diet, dv = weight.loss, wid = Person, 
        between = .(Dietf) )

#3x2 ANOVA

ez_results <- ezANOVA(data = diet, dv = weight.loss, wid = Person, 
        between = .(Dietf, gender), detailed = TRUE, return_aov = TRUE)

ez_results %>% str()
TukeyHSD(ez_results$aov)

diet <- diet %>%
  mutate(age_group = if_else(Age > median(Age), "old", "young"))

diet %>%
  ezANOVA(wid = Person,
          dv = weight.loss,
          between = .(Dietf, gender, age_group))


# Дисперсионный анализ с повторными измерениями ---------------------------

dietlong <- diet %>%
  pivot_longer(cols = c(pre.weight, weight6weeks),
               names_to = "time",
               values_to = "weight")

dietlong_C <- dietlong %>%
  filter(Dietf == "C")
options(scipen = 999)
ezANOVA(data = dietlong_C,
        wid = Person,
        dv = weight,
        within = time)
ezANOVA(data = dietlong,
        wid = Person,
        dv = weight,
        within = time,
        between = Dietf)

ezANOVA(data = diet,
        wid = Person,
        dv = weight.loss,
        between = Dietf)

kruskal.test(weight.loss ~ Dietf, data = diet)
dietlong_C %>% 
  mutate(Person = droplevels(Person)) %>%
  friedman.test(weight ~ time | Person, data = .)

