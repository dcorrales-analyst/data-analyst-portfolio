"""
02_etl_pipeline.py
==================
Pipeline ETL para limpiar el dataset de clientes generado en
01_generate_raw_data.py.

Estructura:
    Extract  → leer CSV crudo
    Transform → normalizar, deduplicar, validar
    Load      → guardar dataset limpio + log de calidad

Cada fase incluye conteos antes/después para trazabilidad.
"""

from __future__ import annotations

import logging
import re
from pathlib import Path

import numpy as np
import pandas as pd

# ----------------------------------------------------------------
# Config
# ----------------------------------------------------------------
RAW_PATH   = Path(__file__).parent / "data" / "raw_customers.csv"
CLEAN_PATH = Path(__file__).parent / "data" / "clean_customers.csv"

logging.basicConfig(
    format="%(asctime)s | %(levelname)-7s | %(message)s",
    datefmt="%H:%M:%S",
    level=logging.INFO,
)
log = logging.getLogger("etl")


# ================================================================
# EXTRACT
# ================================================================
def extract(path: Path) -> pd.DataFrame:
    log.info("EXTRACT — leyendo %s", path.name)
    df = pd.read_csv(path, dtype=str)        # leemos todo como string
    log.info("  filas=%d  columnas=%d", *df.shape)
    return df


# ================================================================
# TRANSFORM
# ================================================================
def normalize_email(s: str | float) -> str | None:
    if pd.isna(s) or not str(s).strip():
        return None
    s = str(s).strip().lower()
    return s if re.match(r"^[^@\s]+@[^@\s]+\.[^@\s]+$", s) else None


def normalize_name(s: str | float) -> str | None:
    if pd.isna(s) or not str(s).strip():
        return None
    s = re.sub(r"\s+", " ", str(s)).strip().title()
    return s


def normalize_phone(s: str | float) -> str | None:
    if pd.isna(s) or not str(s).strip():
        return None
    digits = re.sub(r"\D", "", str(s))         # solo dígitos
    if digits.startswith("0034"):
        digits = digits[2:]
    if len(digits) == 9:
        digits = "34" + digits                 # añadimos prefijo si falta
    if len(digits) == 11 and digits.startswith("34"):
        return "+" + digits
    return None                                # malformado


def transform(df: pd.DataFrame) -> pd.DataFrame:
    log.info("TRANSFORM — iniciando limpieza")
    n0 = len(df)

    # 1. Normalizaciones de strings
    df["email_clean"]    = df["email"].apply(normalize_email)
    df["name_clean"]     = df["full_name"].apply(normalize_name)
    df["phone_clean"]    = df["phone"].apply(normalize_phone)

    # 2. País: imputamos vacíos con la moda (ES en este dataset)
    df["country"] = df["country"].replace("", np.nan)
    mode_country = df["country"].mode().iat[0]
    df["country"] = df["country"].fillna(mode_country)

    # 3. Fechas: probamos varios formatos y combinamos
    raw_date = df["signup_date"]
    parsed = pd.to_datetime(raw_date, format="%Y-%m-%d", errors="coerce")
    fallback_eu   = pd.to_datetime(raw_date, format="%d/%m/%Y", errors="coerce")
    fallback_long = pd.to_datetime(raw_date, format="%B %d, %Y", errors="coerce")
    parsed = parsed.fillna(fallback_eu).fillna(fallback_long)
    df["signup_date"] = parsed

    # 4. Revenue a numérico, vacíos → 0 (asumimos plan Free)
    df["revenue_eur"] = pd.to_numeric(df["revenue_eur"], errors="coerce").fillna(0)

    # 5. Drop si falta email tras limpieza (campo crítico)
    before_email_drop = len(df)
    df = df[df["email_clean"].notna()].copy()
    log.info("  drop por email inválido: %d filas", before_email_drop - len(df))

    # 6. Dedupe por email_clean — conservar el registro con MENOS nulos
    df["null_count"] = df.isna().sum(axis=1)
    df = (df.sort_values("null_count")
            .drop_duplicates(subset="email_clean", keep="first")
            .drop(columns="null_count"))
    log.info("  filas tras dedupe: %d (eliminadas %d duplicadas)",
             len(df), before_email_drop - (before_email_drop - len(df)) - len(df))

    # 7. Flag de outliers de revenue con IQR
    q1, q3 = df["revenue_eur"].quantile([0.25, 0.75])
    iqr     = q3 - q1
    upper   = q3 + 3 * iqr
    df["is_revenue_outlier"] = df["revenue_eur"] > upper
    log.info("  outliers de revenue (>3·IQR): %d", df["is_revenue_outlier"].sum())

    # 8. Selección final de columnas (descartamos los originales sin limpiar)
    df = df.drop(columns=["email", "full_name", "phone"])
    df = df.rename(columns={
        "email_clean": "email",
        "name_clean":  "full_name",
        "phone_clean": "phone",
    })[[
        "id", "full_name", "email", "phone",
        "country", "plan", "signup_date", "revenue_eur", "is_revenue_outlier",
    ]]

    log.info("TRANSFORM — completado: %d → %d filas", n0, len(df))
    return df


# ================================================================
# LOAD
# ================================================================
def load(df: pd.DataFrame, path: Path) -> None:
    log.info("LOAD — escribiendo %s", path.name)
    df.to_csv(path, index=False, encoding="utf-8")
    log.info("  ✅ %d filas guardadas", len(df))


# ================================================================
# Resumen de calidad final
# ================================================================
def quality_report(df: pd.DataFrame) -> None:
    log.info("─" * 60)
    log.info("QUALITY REPORT")
    log.info("  Clientes únicos     : %d", len(df))
    log.info("  Países distintos    : %d", df["country"].nunique())
    log.info("  Planes distintos    : %d", df["plan"].nunique())
    log.info("  Revenue total (€)   : %.2f", df["revenue_eur"].sum())
    log.info("  Revenue medio (€)   : %.2f", df["revenue_eur"].mean())
    log.info("  Outliers marcados   : %d", df["is_revenue_outlier"].sum())
    log.info("  Nulos por columna   :")
    for col, n in df.isna().sum().items():
        if n:
            log.info("     %-15s %d", col, n)
    log.info("─" * 60)


# ================================================================
# MAIN
# ================================================================
def main():
    df_raw   = extract(RAW_PATH)
    df_clean = transform(df_raw)
    load(df_clean, CLEAN_PATH)
    quality_report(df_clean)


if __name__ == "__main__":
    main()
