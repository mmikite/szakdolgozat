import pandas as pd
import numpy as np
import hashlib

def compare_results(result_df: pd.DataFrame, reference_result_path: str) -> dict:
    # --- Referencia DataFrame betöltése ---
    try:
        reference_df = pd.read_pickle(reference_result_path)
    except Exception as e:
        raise ValueError(f"A referencia .pkl fájl betöltése sikertelen: {e}")

    # --- Alapadatok ---
    row_count_result = len(result_df)
    row_count_reference = len(reference_df)

    # --- Oszlopnevek és egyezés ---
    same_columns = list(result_df.columns) == list(reference_df.columns)
    shared_cols = list(set(result_df.columns) & set(reference_df.columns))
    col_diff_ratio = 1 - len(shared_cols) / len(set(result_df.columns) | set(reference_df.columns))

    # --- Normalizálás ---
    def normalize(df: pd.DataFrame) -> pd.DataFrame:
        df = df.copy()
        for c in df.columns:
            if pd.api.types.is_string_dtype(df[c]):
                df[c] = df[c].astype(str).str.strip().str.lower()
            elif pd.api.types.is_numeric_dtype(df[c]):
                df[c] = df[c].round(6)
        return df

    # --- Oszlop-illesztés értékek alapján ---
    def align_columns(df1: pd.DataFrame, df2: pd.DataFrame):
        if set(df1.columns) == set(df2.columns):
            return [(c, c) for c in df1.columns]

        aligned_cols = []
        used_cols = set()
        for col1 in df1.columns:
            best_match = None
            best_overlap = 0
            col1_values = set(df1[col1].astype(str))
            for col2 in df2.columns:
                if col2 in used_cols:
                    continue
                col2_values = set(df2[col2].astype(str))
                overlap = len(col1_values & col2_values)
                if overlap > best_overlap:
                    best_overlap = overlap
                    best_match = col2
            if best_match:
                aligned_cols.append((col1, best_match))
                used_cols.add(best_match)
        return aligned_cols

    aligned_cols = align_columns(result_df, reference_df)

    if not aligned_cols:
        return {
            "columns_match": same_columns,
            "content_exact_match": False,
            "resemblance": 0.0,
            "accuracy_score": 0.0,
            "row_count_result": row_count_result,
            "row_count_reference": row_count_reference,
            "column_diff_ratio": round(col_diff_ratio, 4),
            "row_diff_ratio": 1.0,
            "value_mismatch_ratio": 1.0,
            "aligned_columns": [],
            "diff_rows": None
        }

    # --- Normalizálás és közös nevezőre hozás ---
    result_norm = normalize(result_df[[a[0] for a in aligned_cols]])
    reference_norm = normalize(reference_df[[a[1] for a in aligned_cols]])

    # Egységes oszlopnevek
    reference_norm.columns = result_norm.columns

    # --- Hash-alapú sorrendfüggetlen összevetés ---
    def hash_rows(df: pd.DataFrame):
        df = df.reset_index(drop=True)
        return df.apply(lambda row: hashlib.sha256(
            str(tuple(row.values)).encode("utf-8")
        ).hexdigest(), axis=1)

    result_hashes = set(hash_rows(result_norm))
    reference_hashes = set(hash_rows(reference_norm))

    intersection = result_hashes & reference_hashes
    union = result_hashes | reference_hashes

    resemblance = len(intersection) / len(union) if union else 1.0
    exact_match = resemblance == 1.0 and same_columns

    # --- Pontszámítás ---
    row_diff_ratio = abs(row_count_result - row_count_reference) / max(row_count_result, row_count_reference, 1)
    value_mismatch_ratio = 1 - resemblance
    accuracy_score = 1 - (0.5 * row_diff_ratio + 0.3 * col_diff_ratio + 0.2 * value_mismatch_ratio)
    accuracy_score = max(0, min(accuracy_score, 1))

    # --- Eltérő sorok meghatározása ---
    diff_rows = None
    if not exact_match and not result_norm.empty and not reference_norm.empty:
        try:
            merged = result_norm.merge(reference_norm, how="outer", indicator=True)
            diff_rows = merged[merged["_merge"] != "both"]
        except Exception:
            pass

    # --- Eredmény visszaadása ---
    return {
        "columns_match": same_columns,
        "content_exact_match": exact_match,
        "resemblance": round(resemblance, 4),
        "accuracy_score": round(accuracy_score, 4),
        "row_count_result": row_count_result,
        "row_count_reference": row_count_reference,
        "column_diff_ratio": round(col_diff_ratio, 4),
        "row_diff_ratio": round(row_diff_ratio, 4),
        "value_mismatch_ratio": round(value_mismatch_ratio, 4),
        "aligned_columns": aligned_cols,
        "diff_rows": diff_rows
    }
