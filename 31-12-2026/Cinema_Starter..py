import pandas as pd
import random

rng = random.Random(42)
genres = ["Comedy", "Drama", "Action", "Thriller", "Family"]
cities = ["Hyderabad", "Pune", "Mumbai", "Delhi", "Chennai",
          "Kochi", "Jaipur", "Kolkata", "Bengaluru", "Surat"]
slots = ["MORNING", "AFTERNOON", "EVENING", "NIGHT"]
capacity = pd.Series({"A": 150, "B": 120, "C": 90, "D": 60})

films = pd.DataFrame({
    "FilmID": [f"F{i:04d}" for i in range(1, 2001)],
    "Title": [f"Film {i:04d}" for i in range(1, 2001)],
    "Genre": rng.choices(genres, k=2000),
    "Minutes": [rng.randint(80, 165) for _ in range(2000)]
})

rows = []
for i in range(10000):
    screen = "ABCD"[(i // 4) % 4]
    rows.append([
        i + 1, f"2026-01-{1 + i // 400:02d}",
        f"F{rng.randint(1, 1800):04d}", cities[(i // 40) % 10],
        screen, slots[i % 4], rng.randint(0, int(capacity[screen])),
        rng.choice([120, 150, 180, 200, 250]),
        rng.choice(["GOOD", "FAIR", "EXCELLENT", None])
    ])

columns = ["ShowID", "Date", "FilmID", "City", "Screen",
           "Slot", "Tickets", "Price", "Rating"]
jan = pd.DataFrame(rows, columns=columns)
print(films.shape, jan.shape)

# Question 1
print(films.shape)
print(jan.shape)
print(capacity.loc["C"])
print(jan.iloc[-5:])

# Question 2
comedy = films[(films["Genre"] == "Comedy") &
               (films["Minutes"] < 100)]

print(comedy.sort_values("Minutes").head(10))

# Question 3
films["Length"] = films["Minutes"].apply(
    lambda x: "Long" if x >= 120 else "Standard"
)

print(films.head())

types = {name: "string" for name in columns}
types["ShowID"] = "int32"

raw = pd.read_csv("Screenings.csv", dtype=types,
                  na_values=["?", "-"])

print(raw.shape)

# Question 1
print(raw.head())
print(raw.tail())
raw.info()
print(raw.dtypes)

# Question 2
print(raw.isna().sum())
print("Most missing:", raw.isna().sum().idxmax())

# Question 3
print(raw["Screen"].unique())
print(raw["Slot"].unique())
print(raw["Rating"].unique())

# Question 4
print(raw[raw.duplicated(keep=False)])
print("Duplicates:", raw.duplicated().sum())

raw = raw.drop_duplicates()

# Question 5
shows = pd.concat([jan, raw], ignore_index=True)

print(shows.shape)
print(shows["ShowID"].is_unique)

# Question 1
for col in ["FilmID", "Screen", "Slot", "Rating"]:
    shows[col] = shows[col].str.strip().str.upper()

shows["City"] = shows["City"].str.strip().str.title()

# Question 2
shows["Slot"] = shows["Slot"].replace({
    "AM": "MORNING",
    "PM": "AFTERNOON",
    "EVE": "EVENING"
})

# Question 3
shows["Rating"] = shows["Rating"].replace("", pd.NA)
shows["Rating"] = shows["Rating"].fillna("UNKNOWN")

# Question 4
print("Before conversion:")
print(shows.isna().sum())

shows["Tickets"] = pd.to_numeric(
    shows["Tickets"], errors="coerce"
)

shows["Price"] = pd.to_numeric(
    shows["Price"], errors="coerce"
)

shows["Date"] = pd.to_datetime(
    shows["Date"], errors="coerce"
)

print("After conversion:")
print(shows.isna().sum())

# Step 1
shows = shows.dropna(
    subset=["FilmID", "Date", "Tickets", "Price"]
).copy()

print("Step 1:", len(shows))

# Step 2
shows["Tickets"] = shows["Tickets"].astype(int)
shows["Price"] = shows["Price"].astype(int)

print("Step 2:", len(shows))

# Step 3
shows["Capacity"] = shows["Screen"].map(capacity)

print("Step 3:", len(shows))

# Step 4
shows = shows[
    (shows["Tickets"] >= 0) &
    (shows["Tickets"] <= shows["Capacity"]) &
    (shows["Price"] > 0)
]

print("Step 4:", len(shows))

# Step 5
# Exercise 3 - Final step
clean = shows.reset_index(drop=True)
print("Step 5:", len(clean))

# Exercise 4 - Inner join
report = pd.merge(clean, films, on="FilmID", how="inner")
print(report.shape)

# Exercise 5 - Revenue and Occupancy
report["Revenue"] = report["Tickets"] * report["Price"]

report["OccupancyPct"] = (
    report["Tickets"] / report["Capacity"] * 100
)

print(report.head())

# Question 2
hyd = report[
    (report["City"] == "Hyderabad") &
    (report["Slot"] == "EVENING") &
    (report["OccupancyPct"] >= 90)
]

print(hyd.sort_values("Revenue", ascending=False)
      [["Date", "Title", "Revenue", "OccupancyPct"]]
      .head(10))

# Question 3
film_report = report.groupby(["FilmID", "Title"]).agg(
    TotalShows=("ShowID", "count"),
    TotalTickets=("Tickets", "sum"),
    TotalRevenue=("Revenue", "sum")
)

print(film_report.sort_values(
    "TotalRevenue", ascending=False
).head(5))

# Question 4
city_genre = report.groupby(["City", "Genre"]).agg(
    TotalRevenue=("Revenue", "sum"),
    AverageOccupancy=("OccupancyPct", "mean")
)

city_genre["AverageOccupancy"] = (
    city_genre["AverageOccupancy"].round(2)
)

print(city_genre)

# Question 5
report["CityTotalRevenue"] = (
    report.groupby("City")["Revenue"].transform("sum")
)

print(report[["City", "Revenue", "CityTotalRevenue"]])

# Question 6
slot_report = report.groupby("Slot").agg(
    TotalTickets=("Tickets", "sum"),
    TotalRevenue=("Revenue", "sum")
)

print(slot_report.sort_values(
    "TotalTickets", ascending=False
))

print("Busiest Slot:", slot_report["TotalTickets"].idxmax())

print("Highest Revenue Slot:",
      slot_report["TotalRevenue"].idxmax())

print("Both are same:",
      slot_report["TotalTickets"].idxmax() ==
      slot_report["TotalRevenue"].idxmax())

# Total verification
print("Total Tickets:", report["Tickets"].sum())
print("Total Revenue:", report["Revenue"].sum())


# Question 1 - Pivot Table
pivot = pd.pivot_table(
    report,
    index="City",
    columns="Slot",
    values="Revenue",
    aggfunc="sum",
    fill_value=0
)

print(pivot)
print(pivot.shape)

# Question 2 - Melt
melted = pivot.reset_index().melt(
    id_vars="City",
    var_name="Slot",
    value_name="Revenue"
)

print(melted)
print(melted.shape)

# Question 3 - Compare totals
a = report["Revenue"].sum()
b = pivot.sum().sum()
c = melted["Revenue"].sum()

print("Report Total:", a)
print("Pivot Total:", b)
print("Melted Total:", c)

print("All totals equal:", a == b == c)

# Question 4 - Export CSV
report.to_csv("MatchedShows.csv", index=False)

melted.to_csv("CitySlotRevenue.csv", index=False)

print("Files exported successfully")

