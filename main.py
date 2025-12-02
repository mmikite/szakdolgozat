from evaluation.evaluator import evaluate_query
from evaluation.file_loader import collect_sql_tasks 
from analysis.analysis_elastic import feature_influence_elasticnet 
from analysis.analysis_comparison import create_comparison_visualizations
import pandas as pd
import os
from docx import Document

def main():
    # --- Konfiguráció ---
    base_path = os.path.dirname(os.path.abspath(__file__))
    db_path = os.path.join(base_path, "db", "Chinook_Sqlite.sqlite")
    reference_base_path = os.path.join(base_path, "sql_scripts", "References", "reference_results")
    
    # Dokumentum inicializálása
    doc_path = os.path.join(base_path, "results/graphs.docx")
    doc = Document()
    doc.add_heading("SQL Kiértékelés Jelentés", 0)

    # --- 1. Feladatok összegyűjtése ---
    tasks = collect_sql_tasks(base_path, reference_base_path)

    if not tasks:
        print("Nem található feldolgozandó feladat.")
        return

    print(f"\n--- Elemzés indítása ({len(tasks)} fájl) ---")
    all_results = []

    # --- 2. Végrehajtás ---
    for task in tasks:
        print(f"Végrehajtás: [{task['folder']}/{task['model']}] {task['filename']}")
        
        try:
            metrics = evaluate_query(
                db_path=db_path,
                reference_result_path=task["reference_path"],
                sql_path=task["sql_path"], 
                include_runtime=True
            )
            
            all_results.append({
                "feladat": task["folder"],
                "model": task["model"],
                "file": task["filename"],
                **metrics
            })
            
        except Exception as e:
            print(f"CRITICAL ERROR at {task['filename']}: {e}")

    # --- 3. Elemzés és Vizualizáció ---
    if all_results:
        df = pd.DataFrame(all_results)
        output_excel = os.path.join(base_path, "results/evaluation_results.xlsx")
        df.to_excel(output_excel, index=False)
        print(f"\nNyers adatok elmentve: {output_excel}")

        # --- A. ElasticNet Elemzés---
        target_cols = ["runtime_ms", "accuracy_score", "readability_score"]
        important_features = feature_influence_elasticnet(
            df=df, 
            target_cols=target_cols, 
            output_dir=base_path,
            doc=doc
        )

        # --- B. Összehasonlító ábrák ---
        if important_features:
            create_comparison_visualizations(
                df=df, 
                important_features=important_features, 
                doc=doc
            )
        else:
            print("ElasticNet nem talált fontos feature-öket, a részletes vizualizáció hiányos lehet.")

        # --- Mentés ---
        doc.save(doc_path)
        print(f"\nÁbrák elmentve: {doc_path}")

if __name__ == "__main__":
    main()