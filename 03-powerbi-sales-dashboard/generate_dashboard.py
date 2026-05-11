"""
generate_dashboard.py
=====================
Genera un mockup PNG del dashboard ejecutivo de TiendaModa.
Simula lo que se vería en Power BI Desktop con las medidas DAX
definidas en dax_measures.md.

Output: dashboard_mockup.png  (1600×900 px)
"""

from pathlib import Path

import matplotlib.pyplot as plt
import matplotlib.patches as mpatches
import numpy as np
from matplotlib.gridspec import GridSpec

OUT = Path(__file__).parent / "dashboard_mockup.png"

# ----------------------------------------------------------------
# Paleta corporativa Power BI-like
# ----------------------------------------------------------------
NAVY     = "#0E2A47"
ACCENT   = "#1F77B4"
SUCCESS  = "#2CA02C"
WARN     = "#FF7F0E"
DANGER   = "#D62728"
BG_CARD  = "#F4F6F9"
BG_PAGE  = "#FFFFFF"
GREY     = "#6C757D"

plt.rcParams.update({
    "font.family":      "DejaVu Sans",
    "axes.spines.top":   False,
    "axes.spines.right": False,
    "axes.edgecolor":    "#CCCCCC",
    "axes.labelcolor":   GREY,
    "xtick.color":       GREY,
    "ytick.color":       GREY,
})

# ----------------------------------------------------------------
# Datos simulados (consistentes con los hallazgos del README)
# ----------------------------------------------------------------
months = ["Ene", "Feb", "Mar", "Abr", "May", "Jun",
          "Jul", "Ago", "Sep", "Oct", "Nov", "Dic"]
revenue_2024 = np.array([18, 22, 24, 27, 30, 28, 26, 25, 31, 35, 42, 48]) * 1000
revenue_2025 = np.array([24, 28, 31, 35, 38, 36, 34, 33, 40, 45, 53, 61]) * 1000

categories     = ["Vestidos", "Abrigos", "Pantalones", "Jerseys",
                  "Camisas", "Calzado", "Faldas", "Camisetas"]
category_share = np.array([23, 18, 14, 11, 10, 9, 9, 6])

cities         = ["Madrid", "Milano", "Barcelona", "Roma",
                  "Bilbao", "Valencia", "Sevilla", "Torino"]
city_revenue   = np.array([78, 52, 41, 38, 27, 24, 21, 18])

# ----------------------------------------------------------------
# Layout
# ----------------------------------------------------------------
fig = plt.figure(figsize=(16, 9), facecolor=BG_PAGE)
gs  = GridSpec(
    nrows=4, ncols=12,
    height_ratios=[0.6, 1.5, 2, 2],
    hspace=0.55, wspace=0.6,
    left=0.04, right=0.97, top=0.95, bottom=0.06,
)

# ----------------------------------------------------------------
# Header bar
# ----------------------------------------------------------------
ax_h = fig.add_subplot(gs[0, :])
ax_h.axis("off")
ax_h.add_patch(mpatches.FancyBboxPatch(
    (0, 0), 1, 1, boxstyle="round,pad=0.02",
    facecolor=NAVY, edgecolor="none", transform=ax_h.transAxes))
ax_h.text(0.015, 0.55, "TIENDA MODA  |  Dashboard Ejecutivo de Ventas",
          color="white", fontsize=16, fontweight="bold",
          va="center", transform=ax_h.transAxes)
ax_h.text(0.985, 0.55, "Datos: 2025 YTD  ·  Actualizado: 1h ago",
          color="#B8C5D6", fontsize=10,
          ha="right", va="center", transform=ax_h.transAxes)

# ----------------------------------------------------------------
# KPI cards (fila 1)
# ----------------------------------------------------------------
def draw_kpi(ax, label, value, delta, positive=True, money=True):
    ax.axis("off")
    ax.add_patch(mpatches.FancyBboxPatch(
        (0, 0), 1, 1, boxstyle="round,pad=0.04",
        facecolor=BG_CARD, edgecolor="#E0E5EC",
        linewidth=1, transform=ax.transAxes))
    ax.text(0.06, 0.78, label.upper(), color=GREY,
            fontsize=9, fontweight="bold", transform=ax.transAxes)
    ax.text(0.06, 0.40, value, color=NAVY,
            fontsize=22, fontweight="bold", transform=ax.transAxes)
    color = SUCCESS if positive else DANGER
    arrow = "▲" if positive else "▼"
    ax.text(0.06, 0.12, f"{arrow} {delta} vs Year Ago",
            color=color, fontsize=10, fontweight="bold",
            transform=ax.transAxes)

draw_kpi(fig.add_subplot(gs[1, 0:3]),  "Total Revenue",  "€428.4K", "27.4%", positive=True)
draw_kpi(fig.add_subplot(gs[1, 3:6]),  "Avg Order Value","€87.30",  "8.2%",  positive=True)
draw_kpi(fig.add_subplot(gs[1, 6:9]),  "Active Customers","1,847",  "12.1%", positive=True)
draw_kpi(fig.add_subplot(gs[1, 9:12]), "Gross Margin %", "64.8%",   "1.4 pp", positive=False)

# ----------------------------------------------------------------
# Revenue mensual YoY (fila 2 izquierda)
# ----------------------------------------------------------------
ax1 = fig.add_subplot(gs[2, 0:7])
x = np.arange(len(months))
ax1.bar(x - 0.2, revenue_2024 / 1000, width=0.4, color="#CDD7E3", label="2024")
ax1.bar(x + 0.2, revenue_2025 / 1000, width=0.4, color=ACCENT,    label="2025")
ax1.set_xticks(x); ax1.set_xticklabels(months, fontsize=9)
ax1.set_ylabel("Revenue (k€)", fontsize=9)
ax1.set_title("Revenue mensual vs Year Ago",
              fontsize=12, fontweight="bold", color=NAVY, loc="left", pad=10)
ax1.legend(loc="upper left", frameon=False, fontsize=9)
ax1.grid(axis="y", alpha=0.3)

# ----------------------------------------------------------------
# Mix por categoría (fila 2 derecha) - donut
# ----------------------------------------------------------------
ax2 = fig.add_subplot(gs[2, 7:12])
colors_cat = ["#1F77B4", "#FF7F0E", "#2CA02C", "#D62728",
              "#9467BD", "#8C564B", "#E377C2", "#7F7F7F"]
wedges, _ = ax2.pie(category_share, colors=colors_cat, startangle=90,
                    wedgeprops=dict(width=0.42, edgecolor="white", linewidth=2))
ax2.text(0, 0.06, "€428K", ha="center", va="center",
         fontsize=15, fontweight="bold", color=NAVY)
ax2.text(0, -0.12, "Total Revenue", ha="center", va="center",
         fontsize=8, color=GREY)
ax2.set_title("Mix de revenue por categoría",
              fontsize=12, fontweight="bold", color=NAVY, loc="left", pad=10)
# Leyenda con porcentajes
labels = [f"{c}  {p}%" for c, p in zip(categories, category_share)]
ax2.legend(wedges, labels, loc="center left", bbox_to_anchor=(1.05, 0.5),
           frameon=False, fontsize=8)

# ----------------------------------------------------------------
# Top ciudades (fila 3 izquierda) - barra horizontal
# ----------------------------------------------------------------
ax3 = fig.add_subplot(gs[3, 0:7])
y = np.arange(len(cities))
bars = ax3.barh(y, city_revenue, color=ACCENT, height=0.6)
ax3.set_yticks(y); ax3.set_yticklabels(cities, fontsize=9)
ax3.invert_yaxis()
ax3.set_xlabel("Revenue (k€)", fontsize=9)
ax3.set_title("Top 8 ciudades por revenue",
              fontsize=12, fontweight="bold", color=NAVY, loc="left", pad=10)
for bar, v in zip(bars, city_revenue):
    ax3.text(v + 1.5, bar.get_y() + bar.get_height()/2,
             f"€{v}K", va="center", fontsize=8, color=NAVY, fontweight="bold")
ax3.grid(axis="x", alpha=0.3)

# ----------------------------------------------------------------
# Segmentación de clientes (fila 3 derecha) - barras apiladas RFM
# ----------------------------------------------------------------
ax4 = fig.add_subplot(gs[3, 7:12])
rfm_segments = ["Champions", "Loyal", "At Risk", "New", "Hibernating"]
rfm_pct      = [22, 28, 14, 19, 17]
rfm_revenue  = [62, 18, 11,  6,  3]
rfm_colors   = [SUCCESS, ACCENT, WARN, "#9467BD", DANGER]
y2 = np.arange(len(rfm_segments))
ax4.barh(y2, rfm_pct,     color="#E0E5EC", height=0.4, label="% Clientes")
ax4.barh(y2 + 0.42, rfm_revenue, color=rfm_colors, height=0.4, label="% Revenue")
ax4.set_yticks(y2 + 0.21); ax4.set_yticklabels(rfm_segments, fontsize=9)
ax4.invert_yaxis()
ax4.set_xlabel("%", fontsize=9)
ax4.set_title("Segmentación RFM: clientes vs revenue",
              fontsize=12, fontweight="bold", color=NAVY, loc="left", pad=10)
ax4.legend(loc="lower right", frameon=False, fontsize=8)
ax4.grid(axis="x", alpha=0.3)

# ----------------------------------------------------------------
# Save
# ----------------------------------------------------------------
plt.savefig(OUT, dpi=140, facecolor=BG_PAGE, bbox_inches="tight")
print(f"✅ Dashboard mockup guardado en {OUT}")
