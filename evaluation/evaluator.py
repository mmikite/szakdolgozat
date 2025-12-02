import os
import sqlparse
import sqlfluff
import time
import sqlite3
import pandas as pd
from evaluation.runtime_metrics import measure_runtime_metrics
from evaluation.result_comparator import compare_results


# --- Alap függvények ---

def check_syntax(sql: str) -> bool:
    result = sqlfluff.lint(sql, dialect="sqlite")
    errors = [r for r in result if r["code"].startswith("PRS")]
    return len(errors) == 0


def measure_complexity(sql: str) -> int:
    parsed = sqlparse.parse(sql)
    if not parsed:
        return 0
    tokens = [t for t in parsed[0].flatten() if not t.is_whitespace]
    return len(tokens)


# --- Részletes metrikák ---

def count_keywords(sql: str) -> int:
    tokens = sqlparse.parse(sql)[0].flatten()
    return sum(1 for t in tokens if t.ttype and "Keyword" in str(t.ttype))


def count_joins(sql: str) -> int:
    return sql.upper().count("JOIN")


def count_subqueries(sql: str) -> int:
    return sql.upper().count("(SELECT")


def count_tables(sql: str) -> int:
    return sql.upper().count("FROM") + sql.upper().count("JOIN")


def count_functions(sql: str) -> int:
    functions = ["SUM(", "COUNT(", "AVG(", "MIN(", "MAX(", "COALESCE(", "ROUND("]
    return sum(sql.upper().count(fn) for fn in functions)


def count_conditions(sql: str) -> int:
    sql_upper = sql.upper()
    return sql_upper.count("WHERE") + sql_upper.count("AND") + sql_upper.count("OR")

def count_distincts(sql: str) -> int:
    return sql.upper().count("DISTINCT")

def count_groupbys(sql: str) -> int:
    return sql.upper().count("GROUP BY")

def count_orderbys(sql: str) -> int:
    return sql.upper().count("ORDER BY")

def count_aliases(sql: str) -> int:
    return sql.upper().count(" AS ")

def count_having(sql: str) -> int:
    return sql.upper().count("HAVING")

def count_window_functions(sql: str) -> int:
    keywords = [" OVER(", "ROW_NUMBER(", "RANK(", "DENSE_RANK(", "NTILE("]
    sql_upper = sql.upper()
    return sum(sql_upper.count(k) for k in keywords)


def nesting_depth(sql: str) -> int:
    depth, max_depth = 0, 0
    for char in sql:
        if char == "(":
            depth += 1
            max_depth = max(max_depth, depth)
        elif char == ")":
            depth -= 1
    return max_depth

def count_ctes(sql: str) -> int:
    return sql.upper().count("WITH ")

def count_selected_columns(sql: str) -> int:
    sql_upper = sql.upper()
    if "SELECT" not in sql_upper or "FROM" not in sql_upper:
        return 0
    select_part = sql_upper.split("SELECT")[1].split("FROM")[0]
    return select_part.count(",") + 1 if select_part.strip() else 0


def aggregation_intensity(sql: str) -> float:
    total_funcs = count_functions(sql)
    aggs = sum(sql.upper().count(fn) for fn in ["SUM(", "AVG(", "MIN(", "MAX(", "COUNT("])
    return aggs / max(1, total_funcs)


def join_density(sql: str) -> float:
    return count_joins(sql) / max(1, count_tables(sql))


def condition_density(sql: str) -> float:
    return count_conditions(sql) / max(1, measure_complexity(sql))

# --- Kognitív / olvashatósági metrikák ---

def avg_line_length(sql: str) -> float:
    lines = [line.strip() for line in sql.strip().splitlines() if line.strip()]
    if not lines:
        return 0
    return sum(len(line) for line in lines) / len(lines)


def comment_density(sql: str) -> float:
    comment_tokens = [t for t in sqlparse.parse(sql)[0].flatten() if t.ttype and "Comment" in str(t.ttype)]
    total_tokens = [t for t in sqlparse.parse(sql)[0].flatten()]
    return len(comment_tokens) / max(1, len(total_tokens))


def avg_clause_length(sql: str) -> float:
    sql_upper = sql.upper()
    clauses = ["SELECT", "FROM", "WHERE", "GROUP BY", "HAVING", "ORDER BY"]
    parts = []
    for clause in clauses:
        if clause in sql_upper:
            parts.append(sql_upper.split(clause)[-1])
    if not parts:
        return 0
    token_counts = [len(sqlparse.parse(part)[0].tokens) for part in parts if part.strip()]
    return sum(token_counts) / max(1, len(token_counts))


def keyword_to_token_ratio(sql: str) -> float:
    parsed = sqlparse.parse(sql)
    if not parsed:
        return 0
    tokens = [t for t in parsed[0].flatten() if not t.is_whitespace]
    keyword_count = sum(1 for t in tokens if t.ttype and "Keyword" in str(t.ttype))
    return keyword_count / max(1, len(tokens))


def readability_score(sql: str) -> float:
    return (
        0.4 * (1 / (1 + avg_line_length(sql)))
        + 0.2 * comment_density(sql)
        + 0.2 * keyword_to_token_ratio(sql)
        + 0.2 * (1 / (1 + nesting_depth(sql)))
    )

# --- Kombinált heurisztikus komplexitásmutatók ---

def cognitive_complexity_index(sql: str) -> float:
    return (
        0.3 * count_joins(sql)
        + 0.25 * count_conditions(sql)
        + 0.25 * nesting_depth(sql)
        + 0.2 * count_subqueries(sql)
    )


def structural_complexity_index(sql: str) -> float:
    tokens = measure_complexity(sql)
    return (
        (count_tables(sql) + count_functions(sql) + count_keywords(sql))
        / max(1, tokens)
    )


def overall_query_difficulty(sql: str) -> float:
    return (
        0.25 * measure_complexity(sql)
        + 0.2 * cognitive_complexity_index(sql)
        + 0.15 * count_subqueries(sql)
        + 0.15 * (1 / (1 + readability_score(sql)))  # kevésbé olvasható → nehezebb
        + 0.15 * join_density(sql)
        + 0.1 * condition_density(sql)
    )



# --- Futásidőre utaló (proxy) metrikák ---

def selectivity_score(sql: str) -> float:
    return count_conditions(sql) / max(1, measure_complexity(sql))


def estimated_runtime_score(sql: str) -> float:
    return (
        0.4 * measure_complexity(sql)
        + 0.3 * count_joins(sql)
        + 0.2 * count_functions(sql)
        + 0.1 * count_subqueries(sql)
    )



# --- Fő értékelő függvény ---

def evaluate_query(db_path, reference_result_path, sql_path, include_runtime=True):
 
    # --- 1. SQL fájl beolvasása ---
    if not os.path.exists(sql_path):
        return {"error": f"SQL file not found: {sql_path}", "valid_syntax": False}

    try:
        with open(sql_path, "r", encoding="utf-8") as f:
            sql = f.read().strip()
    except Exception as e:
        return {"error": f"File read error: {str(e)}", "valid_syntax": False}

    if not sql:
        return {"error": "Empty SQL file", "valid_syntax": False}

    # --- Alapszintű ellenőrzések ---
    syntax_valid = check_syntax(sql)
    complexity_score = measure_complexity(sql)


    metrics = {
        # ==========================================================
        # ALAPINFORMÁCIÓK
        # ==========================================================
        "query": sql.strip(),
        "valid_syntax": syntax_valid,

        # ==========================================================
        # SZERKEZETI METRIKÁK
        # ==========================================================
        "complexity_score": complexity_score,
        "keyword_count": count_keywords(sql),
        "join_count": count_joins(sql),
        "subquery_count": count_subqueries(sql),
        "table_count": count_tables(sql),
        "function_count": count_functions(sql),
        "condition_count": count_conditions(sql),
        "nesting_depth": nesting_depth(sql),
        "selected_column_count": count_selected_columns(sql),

        # --- Speciális szerkezeti elemek ---
        "distinct_count": count_distincts(sql),
        "groupby_count": count_groupbys(sql),
        "order_by_count": count_orderbys(sql),
        "having_count": count_having(sql),
        "window_function_count": count_window_functions(sql),
        "cte_count": count_ctes(sql),

        # ==========================================================
        # KOGNITÍV / OLVASHATÓSÁGI METRIKÁK
        # ==========================================================
        "alias_count": count_aliases(sql),
        "avg_line_length": avg_line_length(sql),
        "avg_clause_length": avg_clause_length(sql),
        "keyword_to_token_ratio": keyword_to_token_ratio(sql),
        "comment_density": comment_density(sql),
        "readability_score": readability_score(sql),

        # ==========================================================
        # RELATÍV / SŰRŰSÉGI MUTATÓK
        # ==========================================================
        "aggregation_intensity": aggregation_intensity(sql),
        "join_density": join_density(sql),
        "condition_density": condition_density(sql),

        # ==========================================================
        # KOMBINÁLT HEURISZTIKUS INDEXEK
        # ==========================================================
        "cognitive_complexity_index": cognitive_complexity_index(sql),
        "structural_complexity_index": structural_complexity_index(sql),
        "overall_query_difficulty": overall_query_difficulty(sql),

        # ==========================================================
        # FUTÁSIDŐRE UTALÓ BECSLÉSEK
        # ==========================================================
        "selectivity_score": selectivity_score(sql),
        "estimated_runtime_score": estimated_runtime_score(sql),
    }

    # ==========================================================
    # OPCIONÁLIS: VALÓDI FUTTATÁS ÉS MÉRÉS
    # ==========================================================
    if include_runtime:
        runtime_metrics = measure_runtime_metrics(sql, db_path)
        metrics.update(runtime_metrics["metrics"])
        result_df = runtime_metrics["result_df"]
        # összehasonlítás referencia lekérdezéssel
        reference_comparison = compare_results(result_df=result_df, reference_result_path=reference_result_path)
        metrics.update(reference_comparison)

    return metrics

