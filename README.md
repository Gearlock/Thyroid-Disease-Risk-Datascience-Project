# CAS CS 506: Data Science Tools and Applications

**Group Members**
1. Sanyam Gupta
2. Talha Nadeem
3. Alejo Paullier
4. Shumail Inam

## Video Presentation:

Video discussing our project: https://youtu.be/eC-2sPEtBK0

## Project Description

This project primarily aims to find how data science and machine learning techniques can be applied to the medical domain to better understand and predict thyroid disease risk. The first objective is to analyze thyroid disease risk datasets to identify which patient attributes are most strongly associated with a disease and to understand how these relationships in the dataset vary across different demographic groups. The second objective is to develop feature interpretability and explain which feature is responsible for the modelling decisions. 

### Project Timeline

| Time Period | Planned Work |
|---|---|
| **Sept. 29 – Oct. 11** | Finalize the datasets and data sources. Explore dataset structures, common features, target distributions, missing values, and class imbalance. |
| **Oct. 12 – Oct. 25** | Clean and preprocess the datasets, standardize compatible features, perform initial feature engineering, and create preliminary exploratory visualizations. |
| **October Check-In** | Present preliminary visualizations, explain data collection/cleaning decisions, and show initial modeling experiments or baseline results. |
| **Oct. 26 – Nov. 8** | Finalize most data processing and feature selection. Perform demographic analysis across gender, ethnicity, and other relevant attributes. Train baseline classification models. |
| **Nov. 9 – Nov. 22** | Train and compare multiple models using 5-fold Stratified K-Fold validation. Evaluate Precision, Recall, F1-Score, ROC-AUC, and demographic-specific performance. Produce final-quality visualizations. |
| **November Check-In** | Present nearly finalized data processing, meaningful visualizations, at least 1–2 tested models, model performance results, and interpretations of the findings. |
| **Nov. 23 – Dec. 2** | Improve the strongest models, perform holdout testing and possible cross-dataset validation, analyze feature importance, demographic differences, limitations, and failure cases. |
| **Dec. 3 – Dec. 8** | Finalize the README/report, Makefile, reproducible pipeline, tests, GitHub workflow, figures, and results. Record the 10-minute final presentation. |
| **Dec. 11** | Submit the completed GitHub repository, final report, and presentation. 

## Project Goals

This project aims to explore how data science and machine learning techniques can be applied in the medical domain to better understand and predict hypothyroidism. The first objective is to identify which patient attributes, including demographic information, medical history, and thyroid function measurements, are most strongly associated with hypothyroidism. The second objective is to develop and compare machine learning models, specifically Logistic Regression and XGBoost, based on their predictive performance, generalizability, and feature interpretability. Through this analysis, we aim to understand the trade-offs between classification performance and model interpretability in a medical screening context.

## Data collection and sources

The data used for this project was collected from UC Irvine Machine Learning Repository. It specifically comes from the Garavan Institute in Sydney, Australia. We looked at the allhypo dataset, that being allhypo.names, allhypo.data and allhypo.test. The .data and .test files were created specifically to be used as training and test sets, whereas .names describes the columns in the data and what can be in them. The link to the data can be found here: [UCI Thyroid Disease repository](https://archive.ics.uci.edu/dataset/102/thyroid+disease)

The original files, allhypo.data and allhypo.test, are automatically downloaded using scripts/download_data.py.

## Data Cleaning

The original datasets contain 2,800 training and 972 test observations, each with 29 input attributes. We preserved the original train-test split and applied the following preprocessing steps.

### Missing Values

Missing entries (`?`) were converted to `NaN` when loading the data with pandas.

| Feature | Missing training values | Percentage |
| --- | ---: | ---: |
| TBG | 2,800 | 100.00% |
| T3 | 585 | 20.89% |
| T4U | 297 | 10.61% |
| FTI | 295 | 10.54% |
| TSH | 284 | 10.14% |
| TT4 | 184 | 6.57% |
| Sex | 110 | 3.93% |
| Age | 1 | 0.04% |

We removed `TBG` because it was entirely missing. Other incomplete records were retained to avoid losing valuable observations in an already small and imbalanced dataset.

### Categorical Encoding

Categorical features were encoded using `LabelEncoder`. Missing values were assigned a separate `Missing` category.

### Outlier Handling

Numerical values outside the interval `[Q1 - 1.5 × IQR, Q3 + 1.5 × IQR]` were clipped to the corresponding boundary, using bounds calculated from the training set. This reduced the influence of extreme values without removing observations.

### Numerical Imputation and Standardization

We used `IterativeImputer` with a `RandomForestRegressor` (100 trees, minimum five samples per leaf, 10 imputation iterations, seed 42) to estimate missing numerical values using relationships between patient attributes. Imputed values were restricted to the minimum and maximum of the clipped training features.

The six remaining numerical features (`age`, `TSH`, `T3`, `TT4`, `T4U`, and `FTI`) were standardized using `StandardScaler`, while categorical features were left unchanged. Both transformations were fitted on the training set and reused on the test set.

### Target Transformation and Validation

We separated patient identifiers from the diagnosis and converted the four original diagnostic categories into a binary target: negative cases were assigned `0`, and compensated, primary, and secondary hypothyroidism cases were assigned `1`. Patient identifiers were excluded from model inputs.

After preprocessing, no missing numerical values remained, and all patient records were retained. The imputer did not reach its early stopping criterion within 10 iterations, but successfully filled the missing values. Preprocessing was fitted before cross-validation, meaning validation-fold observations influenced preprocessing parameters; this may make cross-validation estimates optimistic. The held-out test set was not used to fit these transformations.

## Feature Selection or Feature Extraction

We removed `TBG` because it was entirely missing and excluded `TBG_measured` because it was constant. The target and patient identifier were also excluded from model inputs. Both models used the same **27 predictors: six numerical and 21 encoded categorical features**.

### Feature Categories

| Category | Example features |
|---|---|
| Demographics | Age, sex |
| Thyroid function measurements | TSH, T3, TT4, T4U, FTI |
| Medical history | Thyroid surgery, goitre, tumor |
| Treatment information | Thyroxine, lithium, antithyroid medication |
| Measurement indicators | TSH_measured, T3_measured, TT4_measured |
| Referral information | Referral source |

These features provide information about thyroid function, patient characteristics, medical history, and treatment status, making them appropriate for hypothyroidism classification.

### Principal Component Analysis (PCA)

We performed PCA on 28 standardized input features (including `TBG_measured`) to assess dimensionality reduction. The analysis showed that 22 components were required to explain at least 95% of the variance. PCA was used only for exploration; the final models retained the original 27 selected features to preserve interpretability.


## Model Training & Evaluation
For both the allhypo.data and allhypo.test datasets there are 29 attributes and 1 target column, with “?” being read as NaN. Categorical columns are encoded with labelencoder. Numerical columns are clipped using 1.5 x IQR, this accounts for obvious entry errors and removes impact from outliers. Clipping with IQR was seen as acceptable by the team due to the notion that having levels higher or lower than 1.5 x IQR already indicate something significant without adding more by being outside of that range. The TBG column was dropped as this entire column was empty within the datasets. For areas where NaN was present an IterativeImputer was used, using a RandomForestRegressor with 100 trees, these imputed values are clipped by the training max and min. A StandardScaler was applied on the numerical columns.

The data is split into 5 stratified folds for cross validation. Having the folds be stratified meant the data distribution within the folds was the same as the full dataset, this is important due to the large imbalance of classes within the dataset.

The models used were a logistic regressor and xgboost. Both were tested to see their performance on the classification task and feature interpretability task. The results of these are explained below along with visualisations. In summary accuracy was not our only metric to target and improve, due to the imbalance present in the dataset and high penalty for false negatives in medicine. We choose to keep both models because while xgboost performs better as a classifier the logistic regressor provides more valuable information in terms of feature interpretability. The logistic regressor allows us to see which factors impact a person’s chances of having or reducing hypothyroidism and by how much. Whereas xgboost would simply state that a person’s attribute would impact their chances of having hypothyroidism but not if it was a positive or negative impact towards the chances of having the condition.

An attempt was made to apply a stacking model for classification and feature interpretability using a linear regressor, it would be fed the outputs from the logistic regressor and xgboost. This was dropped as no noticeable improvement was made on the classification versus using xgboost on its own and feature interpretability was never as useful as what was shown by logistic regression and supported by xgboost individually. The limited size of the dataset also made it difficult to justify most options for dealing with missing data besides either imputation or zero fill, zero fill would introduce noticeable bias, so imputation was done.


## Results

**Cross-Validation Results:** Logistic Regression and XGBoost were evaluated using 5-fold stratified cross-validation, preserving the original class distribution across folds given the significant class imbalance in the dataset. Both models demonstrated excellent discriminatory performance, achieving mean ROC-AUC scores of 0.992 ± 0.005 and 0.999 ± 0.001, respectively. The aggregated Out-Of-Fold (OOF) confusion matrices reveal an interesting trade-off between the two models. 

Logistic Regression correctly identified 219 out of 220 positive cases, achieving a recall of 99.55%, but generated 102 false positives. XGBoost, on the other hand, substantially reduced the number of false positives to 14, at the expense of missing eight positive cases. Although Logistic Regression achieved higher sensitivity, XGBoost provided a considerably better balance between precision and recall. Furthermore, its lower standard deviation in ROC-AUC suggests more consistent performance across validation folds.

<p align="center">
  <img src="images/cv_results.png" width="800">
</p>

**Test Set Results:** Following cross-validation, both models were trained on the entire training dataset and evaluated on a held-out test set comprising 972 samples, of which 71 were positive cases. Both models maintained exceptional discriminatory performance, achieving ROC-AUC scores of 0.9964 for Logistic Regression and 0.9989 for XGBoost. Notably, both models achieved 100% recall, correctly identifying every positive case without generating any false negatives. However, XGBoost produced only 4 false positives compared to 39 for Logistic Regression, representing an approximately 90% reduction. This translated into substantially higher precision (94.67% vs. 64.55%) and F1-score (0.9726 vs. 0.7845). 

The ability to maintain perfect recall while minimizing false positives is particularly desirable in a medical screening context, as it could reduce unnecessary follow-up examinations without overlooking positive cases. Overall, the test set results are consistent with the cross-validation findings and establish XGBoost as the best-performing model on the evaluated dataset. Nevertheless, validation on independent datasets from different hospitals and patient populations would be necessary to assess its real-world generalizability and clinical applicability.

<p align="center">
  <img src="images/test_results.png" width="800">
</p>

## Model interpretability

Model interpretability is particularly important in healthcare applications, where achieving high predictive performance alone is not sufficient. Understanding which features drive a model's predictions allows us to assess whether its decision-making process aligns with established medical knowledge, identify potentially spurious correlations, and increase confidence in its predictions. To better understand how our models predict hypothyroidism, we analyzed the coefficients of Logistic Regression and the gain-based feature importances of XGBoost. Although these two approaches measure feature importance differently, they provide complementary insights into the behavior of the models.

### Logistic Regression

Logistic Regression offers the advantage of providing both the magnitude and direction of each feature's contribution. **Positive coefficients indicate an increase in the odds of hypothyroidism, while negative coefficients indicate a decrease, holding all other features constant.** More specifically, a one-unit increase in a feature multiplies the odds by the exponential of its corresponding coefficient. 

**Example:** TSH has a coefficient of +4.31, meaning that a one-standard-deviation increase in TSH multiplies the predicted odds of hypothyroidism by approximately 74. This is consistent with the physiological response of the pituitary gland, which typically increases TSH production when thyroid hormone levels are insufficient. Conversely, TT4 (Total Thyroxine) has a coefficient of −2.12, meaning that a one-standard-deviation increase in TT4 multiplies the predicted odds by approximately 0.12, equivalent to an 88% reduction. This is also consistent with the fact that hypothyroidism is generally associated with insufficient thyroid hormone production.

<p align="center">
  <img src="images/interpretability_lr.png" width="600">
</p>

### XGBoost

Unlike Logistic Regression, XGBoost measures feature importance using gain, which quantifies how much a feature contributes to reducing the model's loss when used to make splits across its decision trees. Although gain does not directly reveal the direction of a feature's relationship with the target variable, it provides insight into its relative predictive contribution. Interestingly, despite being fundamentally different algorithms trained independently, **both models identified the same four most important features in the exact same order: TSH, thyroxine treatment, thyroid surgery, and TT4.** Moreover, TSH alone accounted for approximately 80% of XGBoost's normalized gain-based feature importance.

<p align="center">
  <img src="images/interpretability_xgboost.png" width="600">
</p>

Another interesting finding is that demographic and physiological features such as age, sex, and pregnancy received relatively low importance scores in both models. Although these variables may be associated with thyroid disorders, their limited predictive contribution suggests that they provide relatively little additional discriminatory power when thyroid-specific measurements and medical history are already available. It is important to emphasize, however, that low feature importance does not necessarily imply clinical irrelevance, but rather a limited contribution to the predictions of these particular models within the evaluated dataset.


## GitHub Organization and Reproducibility

The Makefile automates dependency installation, dataset collection, and notebook execution.

### Repository Structure

```text
.
├── README.md
├── Makefile
├── requirements.txt
├── cs506-hypothyroidism-prediction-project.ipynb
├── scripts/
│   └── download_data.py
├── images/
├── data/                       # Downloaded UCI files
│   ├── allhypo.data
│   └── allhypo.test
├── outputs/                    # Generated notebook and artifacts
│   ├── thyroid-notebook.executed.ipynb
│   ├── label_encoders.pkl
│   ├── imputer.pkl
│   └── scaler.pkl
└── .venv/                      # Python virtual environment
```

The `data/`, `outputs/`, and `.venv/` directories are generated during execution.

### Installation and Execution

Requirements: Python 3.10+, GNU Make, and internet access for the initial setup. Dependencies are listed in `requirements.txt`, including NumPy, pandas, scikit-learn, XGBoost, Matplotlib, Plotly, ipykernel, and nbconvert.

After cloning the repository, run the following command from its root:

```bash
make
```

This creates the virtual environment, installs dependencies, downloads the dataset, and executes the notebook. The executed notebook is saved to `outputs/thyroid-notebook.executed.ipynb`.

| Command | Description |
| --- | --- |
| `make` / `make all` | Execute the full pipeline |
| `make install` | Install Python dependencies |
| `make data` | Download the training and test datasets |
| `make run` | Set up and execute the notebook |
| `make test` | Run unit tests (requires pytest and a test suite) |
| `make clean` | Remove generated outputs and caches |
| `make distclean` | Also remove downloaded data and virtual environment |
| `make help` | Display available commands |

### Data Collection and Reproducibility

The `scripts/download_data.py` script downloads `allhypo.data` and `allhypo.test` directly from the [UCI Thyroid Disease repository](https://archive.ics.uci.edu/dataset/102/thyroid+disease), skipping existing non-empty files and checking that new downloads are not empty. The notebook defines column names explicitly.

The default input and output directories can be changed using:

```bash
make run DATA_DIR=custom_data OUT_DIR=custom_outputs
```

We preserve the original UCI train-test split, use seed `42` for imputation and seed `12345` for five-fold stratified cross-validation and model training, and apply a classification threshold of `0.5`. The executed notebook and fitted preprocessing artifacts are saved in the output directory. Exact dependency versions are not pinned, so minor numerical differences may occur across environments.
