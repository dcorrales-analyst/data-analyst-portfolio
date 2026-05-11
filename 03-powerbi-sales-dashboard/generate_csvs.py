"""
generate_csvs.py
================
Genera los 4 CSVs del star schema (dim_customers, dim_products,
dim_date, fact_sales) listos para importar en Power BI Desktop.

Datos sintéticos pero internamente consistentes.
"""

import csv
import random
from datetime import date, timedelta
from pathlib import Path

random.seed(7)
DATA_DIR = Path(__file__).parent / "data"
DATA_DIR.mkdir(exist_ok=True)

# ----------------------------------------------------------------
# dim_date
# ----------------------------------------------------------------
SPANISH_MONTHS = ["Enero", "Febrero", "Marzo", "Abril", "Mayo", "Junio",
                  "Julio", "Agosto", "Septiembre", "Octubre", "Noviembre", "Diciembre"]
SPANISH_DAYS = ["Lunes", "Martes", "Miércoles", "Jueves",
                "Viernes", "Sábado", "Domingo"]

with (DATA_DIR / "dim_date.csv").open("w", newline="", encoding="utf-8") as f:
    w = csv.writer(f)
    w.writerow(["date", "year", "quarter", "month", "month_name",
                "day", "day_name", "is_weekend"])
    d = date(2024, 1, 1)
    while d <= date(2026, 12, 31):
        w.writerow([
            d.isoformat(), d.year, (d.month - 1) // 3 + 1, d.month,
            SPANISH_MONTHS[d.month - 1], d.day,
            SPANISH_DAYS[d.weekday()], int(d.weekday() >= 5),
        ])
        d += timedelta(days=1)

# ----------------------------------------------------------------
# dim_customers (200 clientes)
# ----------------------------------------------------------------
FIRST = ["Laura", "Carlos", "Marta", "José", "Ana", "Pedro", "Lucía",
         "Javier", "Elena", "David", "Sofía", "Mario", "Paula",
         "Alessandro", "Giulia", "Marco", "Francesca", "Luca", "Chiara"]
LAST  = ["Gómez", "Ruiz", "López", "Martínez", "Fernández", "Sánchez",
         "Díaz", "Moreno", "Álvarez", "Torres", "Jiménez", "Serrano",
         "Romero", "Rossi", "Bianchi", "Ferrari", "Romano", "Colombo"]
CITIES = {
    "ES": ["Madrid", "Barcelona", "Valencia", "Sevilla", "Bilbao", "Málaga", "Zaragoza"],
    "IT": ["Milano", "Roma", "Torino", "Napoli", "Bologna", "Firenze"],
}
RFM = ["Champions", "Loyal", "At Risk", "New", "Hibernating",
       "Needs Attention", "Cannot Lose"]

customers = []
with (DATA_DIR / "dim_customers.csv").open("w", newline="", encoding="utf-8") as f:
    w = csv.writer(f)
    w.writerow(["customer_id", "email", "full_name", "city", "country",
                "segment", "signup_date", "rfm_segment"])
    for cid in range(1, 201):
        country = random.choice(["ES", "ES", "ES", "IT", "IT"])
        city = random.choice(CITIES[country])
        fn, ln = random.choice(FIRST), random.choice(LAST)
        seg = "B2B" if random.random() < 0.07 else "B2C"
        signup = date(2024, 1, 1) + timedelta(days=random.randint(0, 500))
        rfm = random.choice(RFM)
        w.writerow([cid,
                    f"{fn.lower()}.{ln.lower().replace(' ', '')}@mail.com".replace("á","a").replace("é","e").replace("í","i").replace("ó","o").replace("ú","u").replace("ñ","n"),
                    f"{fn} {ln}", city, country, seg,
                    signup.isoformat(), rfm])
        customers.append((cid, country, signup, seg))

# ----------------------------------------------------------------
# dim_products (40 productos)
# ----------------------------------------------------------------
PRODUCT_DATA = [
    # (name, category, brand, cost, price)
    ("Camiseta básica blanca", "Camisetas", "BasicLine", 4.50, 14.99),
    ("Camiseta básica negra", "Camisetas", "BasicLine", 4.50, 14.99),
    ("Camiseta gráfica", "Camisetas", "UrbanArt", 7.20, 24.99),
    ("Camiseta oversize", "Camisetas", "StreetMood", 6.50, 22.99),
    ("Polo piqué azul", "Polos", "ClassicWear", 9.80, 34.99),
    ("Polo piqué blanco", "Polos", "ClassicWear", 9.80, 34.99),
    ("Polo manga larga", "Polos", "ClassicWear", 11.20, 39.99),
    ("Camisa lino", "Camisas", "CoastalCo", 16.50, 59.99),
    ("Camisa blanca formal", "Camisas", "OfficeFit", 14.20, 49.99),
    ("Camisa cuadros", "Camisas", "WeekendBrand", 12.40, 44.99),
    ("Jersey lana", "Jerseys", "WoolHaus", 22.00, 79.99),
    ("Jersey cashmere", "Jerseys", "PremiumCo", 48.00, 159.99),
    ("Jersey cuello alto", "Jerseys", "WoolHaus", 24.00, 89.99),
    ("Sudadera capucha", "Sudaderas", "StreetMood", 13.50, 44.99),
    ("Sudadera oversize", "Sudaderas", "StreetMood", 14.20, 49.99),
    ("Pantalón chino", "Pantalones", "ClassicWear", 16.80, 54.99),
    ("Vaquero slim", "Pantalones", "DenimLab", 18.50, 64.99),
    ("Vaquero mom-fit", "Pantalones", "DenimLab", 18.50, 64.99),
    ("Pantalón vestir", "Pantalones", "OfficeFit", 22.00, 79.99),
    ("Falda midi", "Faldas", "FemmeChic", 14.20, 49.99),
    ("Falda vaquera", "Faldas", "DenimLab", 12.80, 44.99),
    ("Vestido midi floral", "Vestidos", "FemmeChic", 19.50, 74.99),
    ("Vestido cóctel", "Vestidos", "EveningCo", 28.00, 99.99),
    ("Vestido largo", "Vestidos", "EveningCo", 35.00, 129.99),
    ("Vestido casual", "Vestidos", "FemmeChic", 16.00, 59.99),
    ("Cazadora vaquera", "Abrigos", "DenimLab", 24.50, 89.99),
    ("Abrigo lana camel", "Abrigos", "WoolHaus", 58.00, 199.99),
    ("Chaqueta cuero", "Abrigos", "EdgeStyle", 72.00, 249.99),
    ("Trench beige", "Abrigos", "ClassicWear", 48.00, 169.99),
    ("Plumas largo", "Abrigos", "WinterCo", 68.00, 229.99),
    ("Zapatillas blancas", "Calzado", "StepLab", 22.50, 79.99),
    ("Zapatillas running", "Calzado", "ActiveFit", 28.00, 99.99),
    ("Botas piel", "Calzado", "CraftBoots", 45.00, 149.99),
    ("Botines tacón", "Calzado", "FemmeChic", 32.00, 109.99),
    ("Bolso bandolera", "Accesorios", "LeatherCraft", 32.00, 109.99),
    ("Cinturón piel", "Accesorios", "LeatherCraft", 9.50, 34.99),
    ("Bufanda lana", "Accesorios", "WoolHaus", 8.00, 29.99),
    ("Gorra denim", "Accesorios", "DenimLab", 5.50, 19.99),
    ("Gafas sol", "Accesorios", "SunStyle", 12.00, 49.99),
    ("Mochila piel", "Accesorios", "LeatherCraft", 38.00, 129.99),
]
products = []
with (DATA_DIR / "dim_products.csv").open("w", newline="", encoding="utf-8") as f:
    w = csv.writer(f)
    w.writerow(["product_id", "product_name", "category", "brand",
                "cost", "price", "margin"])
    for pid, (n, cat, br, cost, price) in enumerate(PRODUCT_DATA, start=1):
        margin = round(price - cost, 2)
        w.writerow([pid, n, cat, br, cost, price, margin])
        products.append((pid, cat, cost, price))

# ----------------------------------------------------------------
# fact_sales — ~3000 líneas distribuidas 2024-2025
# ----------------------------------------------------------------
with (DATA_DIR / "fact_sales.csv").open("w", newline="", encoding="utf-8") as f:
    w = csv.writer(f)
    w.writerow(["sale_id", "customer_id", "product_id", "date",
                "quantity", "unit_price", "discount", "revenue", "cost_total"])
    sale_id = 0
    for cid, country, signup, seg in customers:
        # Cada cliente tiene entre 1 y 12 compras
        n_orders = random.choices([1, 2, 3, 5, 8, 12],
                                  weights=[20, 30, 25, 15, 7, 3])[0]
        if seg == "B2B":
            n_orders = max(n_orders, 6)            # B2B compra más
        for _ in range(n_orders):
            days_offset = random.randint(0, (date(2025, 12, 31) - signup).days)
            order_date = signup + timedelta(days=days_offset)
            if order_date > date(2025, 12, 31):
                continue
            # 1-3 productos por orden
            for _ in range(random.randint(1, 3)):
                sale_id += 1
                pid, cat, cost, price = random.choice(products)
                qty = random.choices([1, 2, 3], weights=[70, 22, 8])[0]
                if seg == "B2B":
                    qty *= random.randint(3, 6)
                disc = random.choices(
                    [0, 0.10, 0.20], weights=[80, 15, 5])[0]
                revenue = round(qty * price * (1 - disc), 2)
                cost_total = round(qty * cost, 2)
                w.writerow([sale_id, cid, pid, order_date.isoformat(),
                            qty, price, disc, revenue, cost_total])

print("✅ CSVs generados en", DATA_DIR)
for p in sorted(DATA_DIR.glob("*.csv")):
    print(f"   - {p.name:25}  {p.stat().st_size / 1024:6.1f} KB")
