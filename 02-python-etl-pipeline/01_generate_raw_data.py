"""
01_generate_raw_data.py
=======================
Genera un CSV sintético de 1.000 clientes con problemas de calidad
intencionales (duplicados, formatos inconsistentes, nulos, outliers).

Este es el "dato sucio" sobre el que opera el pipeline ETL.
Solo hay que ejecutarlo UNA vez para tener el dataset inicial.
"""

import csv
import random
from datetime import date, timedelta
from pathlib import Path

import numpy as np

OUTPUT = Path(__file__).parent / "data" / "raw_customers.csv"
OUTPUT.parent.mkdir(parents=True, exist_ok=True)

random.seed(42)
np.random.seed(42)

# ----------------------------------------------------------------
# Catálogos de valores
# ----------------------------------------------------------------
FIRST_NAMES = [
    "Laura", "Carlos", "Marta", "José", "Ana", "Pedro", "Lucía", "Javier",
    "Elena", "David", "Sofía", "Mario", "Paula", "Roberto", "Cristina",
    "Alessandro", "Giulia", "Marco", "Francesca", "Luca", "Chiara", "Andrea",
    "Valentina", "Federico", "Beatrice", "Massimo", "Isabel", "Alberto",
]
LAST_NAMES = [
    "Gómez", "Ruiz", "López", "Martínez", "Fernández", "Sánchez", "Díaz",
    "Moreno", "Álvarez", "Torres", "Jiménez", "Serrano", "Romero", "Navarro",
    "Molina", "Rossi", "Bianchi", "Ferrari", "Romano", "Colombo", "Greco",
    "Conti", "Esposito", "Galli", "Castro", "Vega",
]
COUNTRIES = ["ES", "ES", "ES", "ES", "IT", "IT", "FR", "PT"]  # peso hacia ES/IT
PLANS = ["Free", "Free", "Free", "Basic", "Basic", "Pro", "Pro", "Premium"]


# ----------------------------------------------------------------
# Helpers de "ensuciado"
# ----------------------------------------------------------------
def messy_email(name: str, last: str) -> str:
    """Devuelve un email con casing/formato aleatorio."""
    base = f"{name.lower()}.{last.lower().replace(' ', '')}"
    base = base.replace("á","a").replace("é","e").replace("í","i") \
               .replace("ó","o").replace("ú","u").replace("ñ","n")
    domain = random.choice(["gmail.com", "Gmail.com", "GMAIL.COM",
                            "hotmail.com", "Yahoo.com", "outlook.com"])
    casing = random.random()
    if casing < 0.2:
        return base.upper() + "@" + domain
    if casing < 0.35:
        return base.title() + "@" + domain
    return base + "@" + domain


def messy_name(name: str, last: str) -> str:
    """Añade espacios extra y casing aleatorio."""
    if random.random() < 0.15:
        return f"  {name}   {last}  "          # espacios extra
    if random.random() < 0.10:
        return f"{name.upper()} {last.lower()}"  # casing roto
    return f"{name} {last}"


def messy_phone() -> str:
    """Genera un teléfono español en uno de varios formatos."""
    n = random.randint(600_000_000, 699_999_999)
    s = str(n)
    fmt = random.choice([
        f"+34 {s[:3]} {s[3:6]} {s[6:]}",
        f"+34{s}",
        f"(+34) {s[:3]}-{s[3:6]}-{s[6:]}",
        f"{s}",
        f"0034 {s}",
    ])
    return s if random.random() < 0.05 else fmt  # ~5% sin prefijo


def messy_date(d: date) -> str:
    """Devuelve una fecha en uno de 3 formatos."""
    fmt = random.choice(["iso", "eu", "long"])
    if fmt == "iso":
        return d.isoformat()
    if fmt == "eu":
        return d.strftime("%d/%m/%Y")
    return d.strftime("%B %d, %Y")          # "March 15, 2024"


# ----------------------------------------------------------------
# Generación
# ----------------------------------------------------------------
def generate_row(idx: int) -> dict:
    """Genera UNA fila con contenido potencialmente sucio."""
    fn   = random.choice(FIRST_NAMES)
    ln   = random.choice(LAST_NAMES)
    plan = random.choice(PLANS)

    # Revenue dependiente del plan + ruido + outliers
    base_rev = {"Free": 0, "Basic": 120, "Pro": 480, "Premium": 1_200}[plan]
    revenue  = max(0, base_rev + np.random.normal(0, base_rev * 0.3))
    if random.random() < 0.008:                # 0.8% outliers extremos
        revenue *= random.uniform(8, 15)

    signup = date(2024, 1, 1) + timedelta(days=random.randint(0, 500))

    row = {
        "id":         idx,
        "full_name":  messy_name(fn, ln),
        "email":      messy_email(fn, ln),
        "phone":      messy_phone()       if random.random() > 0.07 else "",
        "country":    random.choice(COUNTRIES) if random.random() > 0.04 else "",
        "plan":       plan,
        "signup_date": messy_date(signup),
        "revenue_eur": round(revenue, 2)  if random.random() > 0.03 else "",
    }
    return row


def main():
    rows = [generate_row(i) for i in range(1, 851)]
    # Inyectamos ~150 duplicados con pequeñas variaciones
    duplicates = []
    for r in random.sample(rows, 150):
        dup = r.copy()
        dup["id"] = len(rows) + len(duplicates) + 1
        dup["email"] = dup["email"].lower() if random.random() < 0.5 else dup["email"].upper()
        dup["phone"] = messy_phone()       # mismo cliente, otro formato de tel
        duplicates.append(dup)
    rows.extend(duplicates)
    random.shuffle(rows)

    fieldnames = ["id", "full_name", "email", "phone", "country",
                  "plan", "signup_date", "revenue_eur"]
    with OUTPUT.open("w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=fieldnames)
        w.writeheader()
        w.writerows(rows)

    print(f"✅ Generadas {len(rows)} filas en {OUTPUT}")


if __name__ == "__main__":
    main()
