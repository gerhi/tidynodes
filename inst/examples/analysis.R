library(dplyr)
library(ggplot2)
library(readr)
library(modelsummary)

#@ Drop setosa, add petal ratio
flowers <- iris |>
  filter(Species != "setosa") |>
  mutate(ratio = Petal.Length / Petal.Width)

#@ Figure 1: Mean sepal length by species
flowers |>
  group_by(Species) |>
  summarise(mean_len = mean(Sepal.Length)) |>
  ggplot(aes(Species, mean_len)) +
  geom_col()

m1 <- lm(Sepal.Length ~ Petal.Length, data = flowers)
m2 <- lm(Sepal.Length ~ Petal.Length + Species, data = flowers)

#@ Table 2: Regression models
modelsummary(list(m1, m2), output = "table2.docx")

#@ Model check in the console
summary(m2)

write_csv(flowers, "flowers_clean.csv")  #@ Cleaned data for the app
