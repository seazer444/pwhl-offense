import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns

from pathlib import Path
from sklearn.preprocessing import StandardScaler
from sklearn.cluster import KMeans
from sklearn.metrics import silhouette_score
from sklearn.decomposition import PCA

# import data
folder = Path.home() / "Desktop" / "PWHL_Data"
df = pd.read_csv(folder / "clustering_data.csv")

# 2025-26 regular season
df = df[df["season"] == "2025-26"].copy()

print(f"Number of skaters: {len(df)}")

folder = folder / "2025-26_results"
folder.mkdir(exist_ok=True)

# features included
features = [
    "goals_per_game",
    "assists_per_game",
    "shots_per_game",
    "shooting_percentage",
    "blocks_per_game",
    "penalty_minutes_per_game",
    "pp_points_per_game"
]

df[features] = df[features].apply(
    pd.to_numeric, errors="coerce"
)

df = df.dropna(subset=features).copy()

X = df[features]

# Standardize features
scaler = StandardScaler()
X_scaled = scaler.fit_transform(X)

# Evaluate different cluster sizes
scores = {}

for k in range(2, 11):
    model = KMeans(
        n_clusters=k,
        random_state=42,
        n_init=20
    )

    labels = model.fit_predict(X_scaled)
    score = silhouette_score(X_scaled, labels)
    scores[k] = score

    print(f"k = {k}: Silhouette = {score:.4f}")

# optimal k
best_k = 2

print(f"\nOptimal number of clusters: {best_k}")

# kmeans model
model = KMeans(
    n_clusters=best_k,
    random_state=42,
    n_init=20
)

df["cluster"] = model.fit_predict(X_scaled) + 1

# pca
pca = PCA(n_components=2)
components = pca.fit_transform(X_scaled)

df["PC1"] = components[:, 0]
df["PC2"] = components[:, 1]

variance = pca.explained_variance_ratio_ * 100

# plot clusters
plt.figure(figsize=(10, 7))

sns.scatterplot(
    data=df,
    x="PC1",
    y="PC2",
    hue="cluster",
    palette="tab10",
    s=60,
    alpha=0.8
)

plt.xlabel(f"PC1 ({variance[0]:.1f}%)")
plt.ylabel(f"PC2 ({variance[1]:.1f}%)")
plt.title("PWHL Skater Archetype Clustering")
plt.legend(title="Cluster")
plt.tight_layout()

plt.savefig(folder / "pca_clusters.png", dpi=300)
plt.close()

# silhouette scores
plt.figure(figsize=(8, 5))
plt.plot(list(scores.keys()), list(scores.values()), marker="o")
plt.xlabel("Number of Clusters")
plt.ylabel("Silhouette Score")
plt.title("Optimal Number of Clusters")
plt.xticks(list(scores.keys()))
plt.tight_layout()

plt.savefig(folder / "silhouette_scores.png", dpi=300)
plt.close()

# cluster profiles
profiles = df.groupby("cluster")[features].mean()

print("\nCluster Profiles:")
print(profiles.round(3))

# cluster heatmap
standardized = pd.DataFrame(X_scaled, columns=features)
standardized["cluster"] = df["cluster"].to_numpy()

heatmap_data = standardized.groupby("cluster").mean()

plt.figure(figsize=(12, 6))

sns.heatmap(
    heatmap_data,
    annot=True,
    cmap="RdBu_r",
    center=0,
    fmt=".2f"
)

plt.title("PWHL Skater Cluster Profiles")
plt.tight_layout()

plt.savefig(folder / "cluster_heatmap.png", dpi=300)
plt.close()

# export
df.to_csv(folder / "clustered_skaters.csv", index=False)
profiles.to_csv(folder / "cluster_profiles.csv")

pd.Series(scores, name="silhouette_score").rename_axis(
    "k"
).to_csv(folder / "silhouette_scores.csv")

print("\nClustering completed successfully.")

offensive_features = [
    "goals_per_game",
    "assists_per_game",
    "shots_per_game",
    "shooting_percentage",
    "pp_points_per_game"
]

# Standardize offensive statistics
offensive_scaled = StandardScaler().fit_transform(
    df[offensive_features]
)

# Calculate composite offensive productivity score
df["offensive_score"] = offensive_scaled.mean(axis=1)

# Rank players by offensive productivity
rankings = df.sort_values(
    "offensive_score", ascending=False
)

# Display top 20 player-seasons
print(rankings[
    ["name", "team_code", "season", "cluster", "offensive_score"]
].head(20).to_string(index=False))

# Export rankings
rankings.to_csv(
    folder / "offensive_rankings.csv",
    index=False
)

top20 = rankings.head(20).copy()

top20["label"] = (
    top20["name"] + " (" + top20["season"].astype(str) + ")"
)

plt.figure(figsize=(10, 9))

sns.barplot(
    data=top20,
    x="offensive_score",
    y="label",
    color="steelblue"
)

plt.xlabel("Offensive Productivity Score")
plt.ylabel("Player")
plt.title("Top 20 PWHL Offensive Player-Seasons")
plt.tight_layout()

plt.savefig(
    folder / "offensive_rankings.png",
    dpi=300
)

plt.close()
