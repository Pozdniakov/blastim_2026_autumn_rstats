library(tidyverse)

heroes <- read_csv("https://raw.githubusercontent.com/Pozdniakov/tidy_stats/refs/heads/master/data/heroes_information.csv",
                   na = c("-99", "-", "NA"))

heroes_good <- heroes %>%
  mutate(good = Alignment == "good") %>%
  select(name, Gender, Weight, good) %>%
  drop_na()

model_glm_full <- glm(good ~ Weight + Gender, data = heroes_good, family = binomial())
summary(model_glm_full)
heroes_good$predicted <- ifelse(predict(model_glm_full, type = "response")>0.5, "good", "bad")
table(heroes_good$good, heroes_good$predicted)

model_glm_simple <- glm(good ~ Gender, data = heroes_good, family = binomial())
summary(model_glm_simple)

glm(Gender ~ Weight, data = heroes_good %>% mutate(Gender = as.factor(Gender)), family = binomial())

#install.packages("lme4")
#install.packages("lmerTest")
library(lme4)
library(lmerTest)
data("sleepstudy")
?sleepstudy
sleepstudy %>%
  ggplot(aes(x = Days, y = Reaction)) +
  geom_line() +
  geom_point() +
  facet_wrap(~Subject) +
  scale_x_continuous(breaks = 0:9) +
  theme_minimal()

sleep_lme0 <- lmer(Reaction ~ Days + (1 |Subject), data = sleepstudy)
sleep_lme1 <- lmer(Reaction ~ Days + (Days|Subject), data = sleepstudy)
sleep_lme2 <- lmer(Reaction ~ Days + (0 + Days|Subject), data = sleepstudy)
sleepstudy$predicted_lme0 <- predict(sleep_lme0)
sleepstudy$predicted_lme1 <- predict(sleep_lme1)
sleepstudy$predicted_lme2 <- predict(sleep_lme2)

#Reaction ~ ДЕНЬ + (1 | ИСПЫТУЕМЫЙ)
#Фиксированный эффект ДЕНЬ, случайный эффект ИСПЫТУЕМЫЙ

sleepstudy %>%
  rename(observed_rt = Reaction) %>%
  pivot_longer(cols = c(observed_rt, predicted_lme0, predicted_lme1, predicted_lme2),
               names_to = "model", values_to = "Reaction") %>%
  #filter(model %in% c("observed_rt", 
  #                    "predicted_lme2")) %>%
  ggplot(aes(x = Days, y = Reaction, colour = model)) +
  geom_line() +
  geom_point() +
  facet_wrap(~Subject) +
  scale_x_continuous(breaks = 0:9) +
  theme_minimal()

anova(sleep_lme0, sleep_lme1)
summary(sleep_lme1)

install.packages("report")
library(report)
report(sleep_lme1)
report(model_glm_full)
