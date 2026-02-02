import numpy as np
import pandas as pd

from sklearn.pipeline import Pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import LeaveOneOut
from sklearn.metrics import (
    accuracy_score,
    roc_auc_score,
    confusion_matrix,
    balanced_accuracy_score,
    matthews_corrcoef,
    f1_score,
    classification_report
)

# -----------------------------
# Config
# -----------------------------
CORR_PATH = "overall ranking.xlsx"
CORR_SHEET = "CorrelationScores"
MAZE_FEAT_PATH = "MazeFeatures1.xlsx"
PATH_FEAT_PATH = "PathFeatures.xlsx"

# Models to compare (rows in correlation.xlsx)
ROW_EXO = "EXO"
ROW_ANG = "EXO_target_angle"  # your angular heuristic row name

# B1: epsilon is 10th percentile of |delta|
EPS_Q = 0.10

# -----------------------------
# Load inputs
# -----------------------------
corr = pd.read_excel(CORR_PATH, sheet_name=CORR_SHEET)
maze_feat = pd.read_excel(MAZE_FEAT_PATH)
path_feat = pd.read_excel(PATH_FEAT_PATH)

# Basic sanity checks
if maze_feat.shape[0] != 25 or path_feat.shape[0] != 25:
    raise ValueError(
        f"Expected 25 rows in feature tables, got maze_feat={maze_feat.shape[0]}, path_feat={path_feat.shape[0]}."
    )

map_cols = [c for c in corr.columns if str(c).startswith("Map_")]
if len(map_cols) != 25:
    raise ValueError(f"Expected 25 Map_* columns in correlation.xlsx, got {len(map_cols)}.")

# Extract EXO and Angular human-likeness scores in Map_1..Map_25 order
def get_row_scores(row_name: str) -> np.ndarray:
    row = corr.loc[corr["Row"] == row_name]
    if row.empty:
        raise ValueError(f"Row '{row_name}' not found in correlation.xlsx under column 'Row'.")
    # Ensure consistent order Map_1..Map_25
    ordered_cols = [f"Map_{i}" for i in range(1, 26)]
    missing = [c for c in ordered_cols if c not in corr.columns]
    if missing:
        raise ValueError(f"Missing columns in correlation.xlsx: {missing}")
    return row[ordered_cols].to_numpy().reshape(-1)

exo_scores = get_row_scores(ROW_EXO)
ang_scores = get_row_scores(ROW_ANG)

# -----------------------------
# Build labels with tie removal (B1)
# -----------------------------
delta = ang_scores - exo_scores
abs_delta = np.abs(delta)

epsilon = np.quantile(abs_delta, EPS_Q)
# tie mask: |delta| < epsilon
tie_mask = abs_delta < epsilon

# Labels: 1 = Angular more human-like, 0 = EXO more human-like
y_all = np.where(delta >= epsilon, 1, np.where(delta <= -epsilon, 0, -1))  # -1 for ties/unlabeled

# Keep only non-ties
keep_idx = np.where(~tie_mask)[0]
y = y_all[keep_idx]

# Build feature matrix X (row alignment assumed Map_1..Map_25)
X_all = pd.concat([maze_feat, path_feat], axis=1).to_numpy()
X = X_all[keep_idx]

# Report dataset summary
maze_ids = np.array([f"Map_{i}" for i in range(1, 26)])
kept_mazes = maze_ids[keep_idx]
tie_mazes = maze_ids[tie_mask]

print("=== E1 Setup Summary ===")
print(f"Total mazes: {len(maze_ids)}")
print(f"Epsilon (B1, {int(EPS_Q*100)}th percentile of |Δ|): {epsilon:.6f}")
print(f"Ties removed: {tie_mask.sum()} -> {list(tie_mazes)}")
print(f"Mazes kept: {len(keep_idx)} -> {list(kept_mazes)}")
print(f"Class counts (kept): Angular=1 -> {(y==1).sum()}, EXO=0 -> {(y==0).sum()}")

# Guard: need both classes to train/evaluate meaningfully
if len(np.unique(y)) < 2:
    raise ValueError("After tie removal, only one class remains. Reduce EPS_Q or use smaller epsilon.")

# -----------------------------
# Leave-One-Maze-Out classification
# -----------------------------
loo = LeaveOneOut()

model = Pipeline(steps=[
    ("scaler", StandardScaler()),
    ("clf", LogisticRegression(
        solver="liblinear",
        class_weight="balanced",  # helps if class imbalance
        random_state=0
    ))
])

y_true = []
y_pred = []
y_prob = []
test_maze = []

for train_idx, test_idx in loo.split(X):
    X_train, X_test = X[train_idx], X[test_idx]
    y_train, y_test = y[train_idx], y[test_idx]

    # If a fold's training data collapses to one class (can happen with small N), skip that fold
    if len(np.unique(y_train)) < 2:
        continue

    model.fit(X_train, y_train)
    pred = model.predict(X_test)[0]

    # Probability for class 1 (Angular)
    if hasattr(model.named_steps["clf"], "predict_proba"):
        prob = model.predict_proba(X_test)[0, 1]
    else:
        prob = np.nan

    y_true.append(int(y_test[0]))
    y_pred.append(int(pred))
    y_prob.append(float(prob))
    test_maze.append(str(kept_mazes[test_idx[0]]))

y_true = np.array(y_true)
y_pred = np.array(y_pred)
y_prob = np.array(y_prob, dtype=float)

# -----------------------------
# Core metrics
# -----------------------------
acc = accuracy_score(y_true, y_pred)
bal_acc = balanced_accuracy_score(y_true, y_pred)
mcc = matthews_corrcoef(y_true, y_pred)
f1_minor = f1_score(y_true, y_pred, pos_label=0)  # minority class is often EXO=0 (if imbalance); this targets EXO explicitly
f1_macro = f1_score(y_true, y_pred, average="macro")

print("\n=== LOO Results (non-tie mazes only) ===")
print(f"Evaluated folds: {len(y_true)} / {len(keep_idx)} (some folds may be skipped if training collapses)")
print(f"Accuracy: {acc:.3f}")
print(f"Balanced Accuracy: {bal_acc:.3f}")
print(f"MCC: {mcc:.3f}")
print(f"F1 (EXO=0 as positive): {f1_minor:.3f}")
print(f"F1 Macro: {f1_macro:.3f}")

# AUC (only if probabilities valid + both classes present)
if len(set(y_true.tolist())) == 2 and not np.isnan(y_prob).any():
    auc = roc_auc_score(y_true, y_prob)
    print(f"AUC: {auc:.3f}")
else:
    print("AUC: not available (need both classes in evaluated folds and valid probabilities).")

cm = confusion_matrix(y_true, y_pred, labels=[0, 1])
print("\nConfusion Matrix (rows=true, cols=pred) for labels [EXO=0, Angular=1]:")
print(cm)

print("\nClassification report:")
print(classification_report(y_true, y_pred, target_names=["EXO(0)", "Angular(1)"], digits=3))

# -----------------------------
# Baselines (important for imbalance)
# -----------------------------
# Majority class baseline (predict the majority label for all evaluated mazes)
counts = pd.Series(y_true).value_counts()
majority_label = int(counts.idxmax())
majority_acc = (y_true == majority_label).mean()
majority_bal_acc = balanced_accuracy_score(y_true, np.full_like(y_true, majority_label))

print("\n=== Baselines ===")
print(f"Majority label in evaluated set: {majority_label} "
      f"(0=EXO, 1=Angular), counts={counts.to_dict()}")
print(f"Majority baseline Accuracy: {majority_acc:.3f}")
print(f"Majority baseline Balanced Accuracy: {majority_bal_acc:.3f}")

# Optional: list per-maze predictions
pred_table = pd.DataFrame({
    "Maze": test_maze,
    "y_true (Angular=1)": y_true.tolist(),
    "y_pred": y_pred.tolist(),
    "p(Angular)": y_prob.tolist()
}).sort_values("Maze")

print("\nPer-maze predictions:")
print(pred_table.to_string(index=False))
