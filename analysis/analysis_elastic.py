import pandas as pd
import numpy as np
from sklearn.preprocessing import StandardScaler
from sklearn.linear_model import ElasticNetCV
from sklearn.multioutput import MultiOutputRegressor
from sklearn.metrics import r2_score
import matplotlib.pyplot as plt
import seaborn as sns
import pickle
import os
import io
from docx.shared import Inches

# Segédfüggvény a Wordbe mentéshez
def save_fig_to_docx(fig, doc, width=6):
    buf = io.BytesIO()
    fig.savefig(buf, format='png', bbox_inches='tight', dpi=300)
    plt.close(fig)
    buf.seek(0)
    doc.add_picture(buf, width=Inches(width))
    doc.add_paragraph("")

def feature_influence_elasticnet(df: pd.DataFrame, target_cols: list, output_dir: str = ".", top_n=15, doc=None):
    print("\n--- ElasticNet Elemzés indítása ---")
    
    # Ellenőrizzük, hogy a célváltozók léteznek-e a DataFrame-ben
    available_targets = [col for col in target_cols if col in df.columns]
    if not available_targets:
        print(f"HIBA: A kért célváltozók ({target_cols}) nem találhatók az adatokban.")
        return None, None, None

    # Numerikus változók
    X = df.select_dtypes(include=[np.number]).drop(columns=available_targets, errors='ignore')
    y = df[available_targets].fillna(0)
    X = X.fillna(0)

    if X.empty:
        print("HIBA: Nincsenek numerikus feature-ök az elemzéshez.")
        return None, None, None

    # Skálázás
    scaler = StandardScaler()
    X_scaled = scaler.fit_transform(X)

    # Multi-output ElasticNetCV
    model = MultiOutputRegressor(
        ElasticNetCV(cv=5, l1_ratio=0.4, random_state=42, max_iter=5000)
    )
    model.fit(X_scaled, y)

    # Predikció és R² score
    y_pred = model.predict(X_scaled)
    r2 = r2_score(y, y_pred, multioutput='raw_values')
    print("R² score-ok:", dict(zip(available_targets, np.round(r2, 3))))

    # Fontossági súlyok
    importance_df = pd.DataFrame(index=X.columns)
    for i, target in enumerate(available_targets):
        coefs = model.estimators_[i].coef_
        importance_df[target] = coefs

    # Kis súlyok kiszűrése
    importance_df = importance_df.loc[(importance_df.abs() > 0.001).any(axis=1)]

    # Átlagos fontosság
    importance_df["avg_importance"] = importance_df.abs().mean(axis=1)
    importance_df = importance_df.sort_values("avg_importance", ascending=False)

    print("\nLegfontosabb metrikák (Top 5):")
    print(importance_df.head(5))

    # ========================
    # Vizualizáció
    # ========================
    plot_df = importance_df.head(top_n).drop(columns=["avg_importance"], errors='ignore')
    
    if not plot_df.empty:
        fig, ax = plt.subplots(figsize=(12, 8))
        sns.heatmap(
            plot_df,
            annot=True, fmt=".2f",
            cmap="coolwarm", center=0,
            ax=ax
        )
        ax.set_title(f"A {top_n} legfontosabb magyarázóváltozó (ElasticNetCV)")
        ax.set_xlabel("Célváltozók")
        ax.set_ylabel("Feature-ök")
        plt.tight_layout()

        if doc is not None:
            doc.add_heading("ElasticNet Feature Importance", level=1)
            save_fig_to_docx(fig, doc)
            print("ElasticNet hőtérkép hozzáadva a Word dokumentumhoz.")
        else:
            plt.show()

    # ========================
    # Mentés
    # ========================
    excel_path = os.path.join(output_dir, "results/feature_importance_elasticnet.xlsx")
    importance_df.to_excel(excel_path)
    print(f"\nEredmény mentve: {excel_path}")

    important_features = importance_df.index.tolist()
    return important_features