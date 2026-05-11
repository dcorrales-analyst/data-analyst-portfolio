"""
03_eda_analysis.py
==================
Análisis exploratorio sobre el dataset limpio (clean_customers.csv).
Genera 4 plots PNG en data/plots/ y un resumen en consola.

Preguntas que responde:
    1. ¿Cómo se distribuyen los clientes por país y plan?
    2. ¿Cuál es la distribución de revenue por plan?
    3. ¿Cómo evoluciona la adquisición mensual de clientes?
    4. ¿Qué cohortes de adquisición performan mejor en revenue?
"""

from pathlib import Path

import matplotlib.pyplot as plt
import pandas as pd
import seaborn as sns

CLEAN_PATH = Path(__file__).parent / "data" / "clean_customers.csv"
PLOTS_DIR  = Path(__file__).parent / "data" / "plots"
PLOTS_DIR.mkdir(parents=True, exist_ok=True)

# Estética
sns.set_theme(style="whitegrid", palette="deep")
plt.rcParams["figure.dpi"] = 110

# ----------------------------------------------------------------
# Carga
# ----------------------------------------------------------------
df = pd.read_csv(CLEAN_PATH, parse_dates=["signup_date"])
print(f"Cargado: {len(df)} clientes, {df['country'].nunique()} países, "
      f"{df['plan'].nunique()} planes.")


# ----------------------------------------------------------------
# Plot 1 — Distribución por país y plan
# ----------------------------------------------------------------
ct = pd.crosstab(df["country"], df["plan"])
fig, ax = plt.subplots(figsize=(8, 5))
ct.plot(kind="bar", stacked=True, ax=ax, edgecolor="white", linewidth=0.5)
ax.set_title("Clientes por país y plan", fontsize=13, fontweight="bold")
ax.set_xlabel("País"); ax.set_ylabel("Clientes")
ax.legend(title="Plan", bbox_to_anchor=(1.02, 1), loc="upper left")
plt.tight_layout()
plt.savefig(PLOTS_DIR / "01_clientes_pais_plan.png", bbox_inches="tight")
plt.close()


# ----------------------------------------------------------------
# Plot 2 — Distribución de revenue por plan (boxplot, sin outliers)
# ----------------------------------------------------------------
df_no_out = df[~df["is_revenue_outlier"]]
fig, ax = plt.subplots(figsize=(8, 5))
sns.boxplot(data=df_no_out, x="plan", y="revenue_eur",
            order=["Free", "Basic", "Pro", "Premium"], ax=ax)
ax.set_title("Distribución de revenue por plan (sin outliers)",
             fontsize=13, fontweight="bold")
ax.set_xlabel("Plan"); ax.set_ylabel("Revenue (€)")
plt.tight_layout()
plt.savefig(PLOTS_DIR / "02_revenue_por_plan.png", bbox_inches="tight")
plt.close()


# ----------------------------------------------------------------
# Plot 3 — Adquisición mensual de clientes
# ----------------------------------------------------------------
monthly = (df.set_index("signup_date")
             .resample("ME")["id"].count()
             .rename("new_customers"))
fig, ax = plt.subplots(figsize=(10, 5))
monthly.plot(ax=ax, marker="o", linewidth=2)
ax.set_title("Adquisición mensual de clientes",
             fontsize=13, fontweight="bold")
ax.set_xlabel("Mes"); ax.set_ylabel("Nuevos clientes")
ax.fill_between(monthly.index, monthly.values, alpha=0.15)
plt.tight_layout()
plt.savefig(PLOTS_DIR / "03_adquisicion_mensual.png", bbox_inches="tight")
plt.close()


# ----------------------------------------------------------------
# Plot 4 — Revenue medio por cohorte de adquisición (mes)
# ----------------------------------------------------------------
df["cohort"] = df["signup_date"].dt.to_period("M").dt.to_timestamp()
cohort_rev   = (df.groupby("cohort")["revenue_eur"]
                  .mean()
                  .rename("avg_revenue"))
fig, ax = plt.subplots(figsize=(10, 5))
ax.bar(cohort_rev.index, cohort_rev.values, width=20, edgecolor="white")
ax.set_title("Revenue medio por cohorte de adquisición",
             fontsize=13, fontweight="bold")
ax.set_xlabel("Cohorte (mes de signup)"); ax.set_ylabel("Revenue medio (€)")
plt.tight_layout()
plt.savefig(PLOTS_DIR / "04_revenue_por_cohorte.png", bbox_inches="tight")
plt.close()


# ----------------------------------------------------------------
# Resumen ejecutivo en consola
# ----------------------------------------------------------------
print("\n" + "=" * 60)
print("RESUMEN EJECUTIVO")
print("=" * 60)

# Pareto: % revenue del top 20% de clientes
top20_n   = int(len(df) * 0.2)
top20_rev = df.nlargest(top20_n, "revenue_eur")["revenue_eur"].sum()
print(f"\n• Top 20% de clientes ({top20_n}) genera "
      f"{top20_rev / df['revenue_eur'].sum() * 100:.1f}% del revenue.")

# Plan dominante en revenue
plan_share = df.groupby("plan")["revenue_eur"].sum().sort_values(ascending=False)
top_plan, top_rev = plan_share.index[0], plan_share.iat[0]
print(f"• Plan {top_plan} aporta {top_rev / df['revenue_eur'].sum() * 100:.1f}% "
      f"del revenue total.")

# País dominante
country_share = df["country"].value_counts(normalize=True)
print(f"• Top 2 países por base de clientes: "
      f"{country_share.index[0]} ({country_share.iat[0]*100:.1f}%) y "
      f"{country_share.index[1]} ({country_share.iat[1]*100:.1f}%).")

print(f"\n📊 Plots guardados en: {PLOTS_DIR}")
