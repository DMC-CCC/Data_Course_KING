# Loading Packages

library(modelr)
library(easystats)
library(broom)
library(tidyverse)
library(fitdistrplus)

# + Write a script that:
#   1.  loads the "/Data/mushroom_growth.csv" data set

read.csv("../../Data/mushroom_growth.csv")
Mushroom1 <- read.csv("../../Data/mushroom_growth.csv") #creates the mushroom 1 DF
glimpse(Mushroom1) #This tells us what class each of the columns is
Mushroom1 <- Mushroom1 %>% mutate(
  Species = as.factor(Species), 
  Humidity = as.factor(Humidity)
) #Unsure if this step is necessary but we're going to toss it in and see what happens
glimpse(Mushroom1)

# 2.  creates several plots exploring relationships between the response and predictors

ggplot(Mushroom1, aes(x=Light,y=GrowthRate)) + #Looks at the relationship between light and growth rate but there's only 3 variables for light so its just ok
  geom_point() + 
  facet_wrap(~ Species) + #Gives two different graphs based on species
  geom_smooth(method = "lm") +
  theme_minimal()

ggplot(Mushroom1, aes(x=Nitrogen,y=GrowthRate)) + #Nitrogen and Growth rate
  geom_point() + 
  facet_wrap(~ Species) +
  geom_smooth(method = "lm") +
  theme_minimal()

ggplot(Mushroom1, aes(x=Humidity,y=GrowthRate)) + #Humidity and Growth rate separated by species. No line appears on this one I guess maybe because it's only two variables?
  geom_point() + 
  facet_wrap(~ Species) +
  geom_smooth(method = "lm") +
  theme_minimal()

ggplot(Mushroom1, aes(x=Humidity,y=GrowthRate)) + #Humidity and Growth faceted by temperature
  geom_point() + 
  facet_wrap(~ Temperature) +
  geom_smooth(method = "lm") +
  theme_minimal()

# 3.  defines at least 4 models that explain the **dependent variable "GrowthRate"**

mod1 = lm(GrowthRate ~ Light, data = Mushroom1)

mod2 = lm(GrowthRate ~ Nitrogen, data = Mushroom1)

mod3 = lm(GrowthRate ~ Humidity, data = Mushroom1)

mod4 = lm(GrowthRate ~ Temperature, data = Mushroom1)

mod5 = lm(GrowthRate ~ Light + Nitrogen, data = Mushroom1)

mod6 = lm(GrowthRate ~ Humidity + Temperature, data = Mushroom1)

mod7 = lm(GrowthRate ~ Humidity + Nitrogen, data = Mushroom1)

mod8 = lm(GrowthRate ~ Light + Temperature, data = Mushroom1)

mod9 = lm(GrowthRate ~ Light:Nitrogen, data = Mushroom1)

mod10 = lm(GrowthRate ~ Humidity:Temperature, data = Mushroom1)

mod11 = lm(GrowthRate ~ Humidity:Nitrogen, data = Mushroom1)

mod12 = lm(GrowthRate ~ Light:Temperature, data = Mushroom1)

mod13 = lm(GrowthRate ~ Light*Nitrogen, data = Mushroom1)

mod14 = lm(GrowthRate ~ Humidity*Temperature, data = Mushroom1)

mod15 = lm(GrowthRate ~ Humidity*Nitrogen, data = Mushroom1)

mod16 = lm(GrowthRate ~ Light*Temperature, data = Mushroom1)

summary(mod1)
summary(mod2)
summary(mod3)
summary(mod4)
summary(mod5)
summary(mod6)
summary(mod7)
summary(mod8)
summary(mod9)
summary(mod10)
summary(mod11)
summary(mod12)
summary(mod13)
summary(mod14)
summary(mod15)
summary(mod16)

# 4.  calculates the mean sq. error of each model

mean(mod1$residuals^2)
mean(mod2$residuals^2)
mean(mod3$residuals^2)
mean(mod4$residuals^2)
mean(mod5$residuals^2)
mean(mod6$residuals^2)
mean(mod7$residuals^2)
mean(mod8$residuals^2)
mean(mod9$residuals^2)
mean(mod10$residuals^2)
mean(mod11$residuals^2)
mean(mod12$residuals^2)
mean(mod13$residuals^2)
mean(mod14$residuals^2)
mean(mod15$residuals^2)
mean(mod16$residuals^2)

# 5.  selects the best model you tried

## Genuinely they're all terrible. Maybe I just didn't create a good model. These values are crazy but the best of them all is going to be mod16. Although to make my life easier, I'm going to run with mod1 so that I only have to deal with 1 variable.

# 6.  adds predictions based on new hypothetical values for the independent variables used in your model

new_data <- expand_grid( 
  Light = seq(0, 30, by = 5)) #Creates hypothetical values

Mushroom_hyp <- new_data %>% 
  add_predictions(mod1, var = "GrowthRate") %>% 
  mutate(PredType = "Hypothetical") #Creates hypothetical predictions based on the model

Mushroom_real <- Mushroom1 %>%
  mutate(PredType = "Real") #Creates real predictions based on the model

# 7.  plots these predictions alongside the real data

ggplot() +
  geom_point(data = Mushroom_real, aes(x = Light, y = GrowthRate, color = Species)) +
  geom_line(data = Mushroom_hyp, aes(x = Light, y = GrowthRate), 
            linetype = "dashed") +
  geom_point(data = Mushroom_hyp, aes(x = Light, y = GrowthRate))

# + Upload responses to the following as a numbered plain text document to Canvas:
# 1.  Are any of your predicted response values from your best model scientifically meaningless? Explain.
report(mod1)
# 2.  In your plots, did you find any non-linear relationships?  Do a bit of research online and give a link to at least one resource explaining how to deal with modeling non-linear relationships in R.
# 3.  Write the code you would use to model the data found in "/Data/non_linear_relationship.csv" with a linear model (there are a few ways of doing this)
read.csv("../../Data/non_linear_relationship.csv")
#I wrote this assuming all the packages were already loaded since we did this at the end of a lengthy assignment that already has a line to add packages. 
Non_linear <- read.csv("../../Data/non_linear_relationship.csv")
glimpse(Non_linear)

ggplot(data = Non_linear, aes(x = predictor, y = response)) + 
  geom_point()

ggplot(Non_linear, aes(x = log(predictor), y = response)) +
  geom_point() #Not much different from the first graph. Definitely exponential

mod_log <- lm(log(response) ~ predictor, data = Non_linear) #Creates a logrythmic model of the data

grid <- data.frame(
  predictor = seq(min(Non_linear$predictor, na.rm = TRUE), max(Non_linear$predictor, na.rm = TRUE), length.out = 100)
) #Creates the predictor sequence in a new object called grid. This will allow me to create the curved line that will fit the Non_linear data.

grid$y_hat <- exp(predict(mod_log, newdata = grid)) #adds the y column to the grid df

# Plot raw points and the fitted exponential curve
ggplot(Non_linear, aes(x = predictor, y = response)) +
  geom_point() +
  geom_line(data = grid, aes(y = y_hat), color = "blue", linewidth = 1) +
  theme_bw()
