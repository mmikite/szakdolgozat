import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns
import numpy as np
import io
from docx.shared import Inches

def save_fig_to_docx(fig, doc, width=6):
    buf = io.BytesIO()
    fig.savefig(buf, format='png', bbox_inches='tight', dpi=300)
    plt.close(fig)
    buf.seek(0)
    doc.add_picture(buf, width=Inches(width))
    doc.add_paragraph("")

def create_comparison_visualizations(df: pd.DataFrame, important_features: list, doc):
    print("\n--- Összehasonlító vizualizációk generálása ---")
    
    # --- Adat-előkészítés ---
    if "prompt_strategy" not in df.columns:
        df["prompt_strategy"] = df["file"].str.split("_").str[2].fillna("Unknown")

    target_cols = ["runtime_ms", "accuracy_score", "readability_score"]
    
    valid_features = [f for f in important_features if f in df.columns]
    valid_targets = [t for t in target_cols if t in df.columns]
    
    columns_to_keep = ["model", "feladat", "prompt_strategy"] + valid_features + valid_targets
    df_filtered = df[columns_to_keep].copy()

    df_grouped = (
        df_filtered
        .groupby(["model", "feladat", "prompt_strategy"])
        .agg({col: "mean" for col in valid_features + valid_targets})
        .reset_index()
    )

    doc.add_heading("Részletes összehasonlító elemzés", level=1)

    # --- 1. Hőtérkép: Modellek vs Feladat -> Runtime ---
    if "runtime_ms" in df_grouped.columns:
        pivot_runtime = df_grouped.pivot_table(index="model", columns="feladat", values="runtime_ms", aggfunc="mean")
        fig, ax = plt.subplots(figsize=(12, 6))
        sns.heatmap(pivot_runtime, annot=True, fmt=".0f", cmap="coolwarm", ax=ax)
        ax.set_title("Modellek és feladatok szerinti átlagos futási idő (ms)")
        save_fig_to_docx(fig, doc)

    # --- 2. Prompt stratégiák vs Runtime ---
    if "runtime_ms" in df_filtered.columns:
        pivot_prompt_runtime = df_filtered.pivot_table(index="prompt_strategy", columns="feladat", values="runtime_ms", aggfunc="mean")
        fig, ax = plt.subplots(figsize=(10, 6))
        pivot_prompt_runtime.plot(kind="bar", ax=ax)
        ax.set_title("Prompt stratégiák átlagos futási ideje")
        ax.set_ylabel("Idő (ms)")
        plt.tight_layout()
        save_fig_to_docx(fig, doc)

    # --- 3. Prompt stratégiák vs Accuracy ---
    if "accuracy_score" in df_filtered.columns:
        pivot_prompt_acc = df_filtered.pivot_table(index="prompt_strategy", columns="feladat", values="accuracy_score", aggfunc="mean")
        fig, ax = plt.subplots(figsize=(10, 6))
        pivot_prompt_acc.plot(kind="bar", ax=ax)
        ax.set_title("Prompt stratégiák pontossága (Accuracy)")
        plt.tight_layout()
        save_fig_to_docx(fig, doc)

    # --- 4. Scatter: Runtime vs Accuracy ---
    if "runtime_ms" in df_filtered.columns and "accuracy_score" in df_filtered.columns:
        df_norm = df_filtered.copy()
        # Z-score normalizálás feladatonként
        df_norm["runtime_ms_norm"] = df_norm.groupby("feladat")["runtime_ms"].transform(
            lambda x: (x - x.mean()) / x.std() if x.std() != 0 else 0
        )
        fig, ax = plt.subplots(figsize=(10, 6))
        sns.scatterplot(data=df_norm, x="runtime_ms_norm", y="accuracy_score", hue="model", s=100, ax=ax)
        ax.set_title("Normalizált futási idő vs. Pontosság")
        plt.tight_layout()
        save_fig_to_docx(fig, doc)

    # --- 5. Accuracy eloszlás (Boxplot) ---
    if "accuracy_score" in df_filtered.columns:
        feladatok = df_filtered['feladat'].unique()
        tasks_to_plot = feladatok[:3] # Max 3 feladat
        fig, axes = plt.subplots(1, len(tasks_to_plot), figsize=(6 * len(tasks_to_plot), 5))
        if len(tasks_to_plot) == 1: axes = [axes]

        for idx, task in enumerate(tasks_to_plot):
            task_data = df_filtered[df_filtered['feladat'] == task]
            sns.boxplot(data=task_data, x='model', y='accuracy_score', ax=axes[idx])
            axes[idx].set_title(f'Pontosság eloszlása - {task}')
            axes[idx].tick_params(axis='x', rotation=45)
        plt.tight_layout()
        save_fig_to_docx(fig, doc)

    # --- 6. Rangsor ---
    # Ellenőrizzük, hogy minden metrika megvan-e a rangsoroláshoz
    required_cols = ["accuracy_score", "runtime_ms", "readability_score"]
    if all(col in df_grouped.columns for col in required_cols):
        df_ranked = df_grouped.copy()
        
        # Normalizálás [0,1]
        for col in ["accuracy_score", "readability_score"]:
            df_ranked[col + '_norm'] = df_ranked.groupby('feladat')[col].transform(
                lambda x: (x - x.min()) / (x.max() - x.min()) if (x.max() - x.min()) != 0 else 0
            )
        
        # Runtime inverz normalizálás
        df_ranked['runtime_norm'] = df_ranked.groupby('feladat')['runtime_ms'].transform(
            lambda x: 1 - (x - x.min()) / (x.max() - x.min()) if (x.max() - x.min()) != 0 else 0
        )

        df_ranked['total_score'] = (
            0.7 * df_ranked['accuracy_score_norm'] + 
            0.2 * df_ranked['runtime_norm'] + 
            0.1 * df_ranked['readability_score_norm']
        )

        ranking = df_ranked.groupby('model')['total_score'].mean().sort_values(ascending=False)
        
        doc.add_heading("Összesített Modell Rangsor", level=2)
        doc.add_paragraph("Súlyozás: 70% Pontosság, 20% Sebesség, 10% Olvashatóság")

        fig, ax = plt.subplots(figsize=(10, 6))
        ranking.plot(kind='barh', color='skyblue', ax=ax)
        ax.set_title('Modellek összesített rangsora')
        plt.tight_layout()
        save_fig_to_docx(fig, doc)
    
    print("Összehasonlító ábrák hozzáadva a dokumentumhoz.")