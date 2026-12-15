# Predicting which funding applications get approved

500 past applications, three classifiers compared on a held-out test set of 167.

| Model | Test accuracy | Recall on approvals | AUC |
|---|---|---|---|
| Neural network | 95% | 82% | 0.90 |
| Decision tree | 94% | 85% | 0.91 |
| Logistic regression | 93% | 73% | 0.85 |

The decision tree scored 100% on training data but 94% on new data, a sign of overfitting. Full analysis in `grant_approval_model.ipynb`.

Tools: Python, pandas, scikit-learn, seaborn, Excel.
