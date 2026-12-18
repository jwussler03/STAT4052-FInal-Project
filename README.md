# STAT 4052 Final Project

## Classification of Diabetes Using Statistical Machine Learning Methods

Author: Justin Wussler

Course: STAT 4052 - Statistical Machine Learning II

## Project Overview

This project compares three classification methods for predicting diabetes status using demographic, physical, and lifestyle characteristics.

The three methods are:

- Logistic Regression
- Linear Discriminant Analysis (LDA)
- Random Forest

The models are evaluated using the same held-out testing dataset.

## Dataset

The dataset contains 6,001 observations from the 2021-2023 National Health and Nutrition Examination Survey (NHANES).

Dataset source:
https://github.com/void040214-afk/nhanes-diabetes-2021-2023

## Repository Contents

- finalroject.R: Complete R code for data preparation, exploratory data analysis, model fitting, parameter tuning, evaluation, and figure generation.
- README.md: Project description and reproducibility instructions.

## Required R Packages

- MASS
- randomForest
- caret
- pROC

## Reproducing the Analysis

1. Download the NHANES diabetes dataset from the dataset source above.
2. Save nhanes_diabetes_2021_2023.csv in the working directory.
3. Install the required R packages.
4. Open finalroject.R in RStudio.
5. Set the working directory to the folder containing the dataset.
6. Run the script from beginning to end.

A random seed of 4052 was used to support reproducibility.

## Results

| Metric | Logistic Regression | LDA | Random Forest |
|---|---:|---:|---:|
| Accuracy | 0.8360 | 0.8376 | 0.8468 |
| Sensitivity | 0.1896 | 0.2038 | 0.2370 |
| Specificity | 0.9737 | 0.9727 | 0.9768 |
| Precision | 0.6061 | 0.6143 | 0.6849 |
| F1-score | 0.2888 | 0.3060 | 0.3521 |
| Balanced Accuracy | 0.5817 | 0.5883 | 0.6069 |
| AUC | 0.8172 | 0.8173 | 0.8271 |

Random forest achieved the best overall predictive performance. However, all three models had low sensitivity, highlighting the limitations of classification with imbalanced data.
