from collections import Counter, defaultdict
from statistics import mean, median, pstdev

from generate_data import build_dataset


FOCAL_CELLS = (
    ("Andheri-Bandra West", "Evening"),
    ("Whitefield-Marathahalli", "Morning"),
    ("Koramangala-HSR", "Afternoon"),
)


def day_part_of(hour):
    if hour <= 10:
        return "Morning"
    if hour <= 15:
        return "Afternoon"
    if hour <= 20:
        return "Evening"
    return "Late night"


def main():
    data = build_dataset()
    clusters = {row["cluster_id"]: row for row in data["clusters"]}
    stores = {row["store_id"]: row for row in data["dark_stores"]}
    categories = {row["category_id"]: row["category_name"] for row in data["categories"]}
    orders = data["orders"]

    def cluster_name(order):
        store = stores[order["store_id"]]
        return clusters[store["cluster_id"]]["cluster_name"]

    def city_name(order):
        store = stores[order["store_id"]]
        return clusters[store["cluster_id"]]["city"]

    by_hour = defaultdict(list)
    by_cluster = defaultdict(list)
    by_category = defaultdict(list)
    by_cell = defaultdict(list)
    by_city_week = defaultdict(list)
    for order in orders:
        by_hour[order["order_hour"]].append(order)
        by_cluster[cluster_name(order)].append(order)
        by_category[categories[order["category_id"]]].append(order)
        by_cell[(cluster_name(order), order["day_part"])].append(order)
        by_city_week[(city_name(order), order["order_week"])].append(order)

    mismatches = sum(
        order["day_part"] != day_part_of(order["order_hour"]) for order in orders
    )
    flag_disagreements = sum(
        order["within_10_min"] != (order["delivery_minutes"] <= 10)
        for order in orders
    )
    print("Dataset self-check")
    print(f"clusters={len(data['clusters'])} stores={len(data['dark_stores'])} "
          f"categories={len(data['categories'])} orders={len(orders)}")
    print(f"delivery_minutes_sum={sum(o['delivery_minutes'] for o in orders)}")
    print(f"order_value_inr_sum={sum(o['order_value_inr'] for o in orders)}")
    print(f"day_part_mismatches={mismatches} flag_disagreements={flag_disagreements}")

    def report(title, groups):
        print(f"\n{title}")
        print("label | orders | compliance_pct | avg_delivery_minutes")
        for label, rows in groups:
            compliance = 100 * mean(o["within_10_min"] for o in rows)
            avg_delivery = mean(o["delivery_minutes"] for o in rows)
            print(f"{label} | {len(rows)} | {compliance:.1f} | {avg_delivery:.2f}")

    report("By hour", sorted(by_hour.items()))
    report("By cluster", sorted(by_cluster.items()))
    report("By category", sorted(by_category.items()))

    print("\nCluster/day-part cells")
    print("cluster | day_part | orders | compliance_pct | avg_delivery_minutes | late_orders")
    for (cluster, day_part), rows in sorted(by_cell.items()):
        compliant_rate = mean(o["within_10_min"] for o in rows)
        late = sum(not o["within_10_min"] for o in rows)
        print(f"{cluster} | {day_part} | {len(rows)} | "
              f"{100 * compliant_rate:.1f} | "
              f"{mean(o['delivery_minutes'] for o in rows):.2f} | {late}")

    qualified = [
        (cell, rows) for cell, rows in by_cell.items() if len(rows) >= 100
    ]
    bottlenecks = sorted(
        qualified,
        key=lambda item: mean(o["within_10_min"] for o in item[1]),
    )[:3]
    all_late = sum(not o["within_10_min"] for o in orders)
    print("\nThree lowest-compliance cells with at least 100 orders")
    print("rank | cell | orders | compliance_pct | late_orders | late_share_pct")
    for rank, (cell, rows) in enumerate(bottlenecks, 1):
        late = sum(not o["within_10_min"] for o in rows)
        print(f"{rank} | {cell[0]} - {cell[1]} | {len(rows)} | "
              f"{100 * mean(o['within_10_min'] for o in rows):.1f} | "
              f"{late} | {100 * late / all_late:.1f}")

    print("\nStage excess in focal cells (baseline: all orders)")
    baseline_pick = mean(o["pick_minutes"] for o in orders)
    baseline_ride = mean(o["ride_minutes"] for o in orders)
    print("cell | pick_mean | pick_excess | ride_mean | ride_excess | slow_stage")
    for cell in FOCAL_CELLS:
        rows = by_cell[cell]
        pick_mean = mean(o["pick_minutes"] for o in rows)
        ride_mean = mean(o["ride_minutes"] for o in rows)
        pick_excess = pick_mean - baseline_pick
        ride_excess = ride_mean - baseline_ride
        stage = "picking" if pick_excess > ride_excess else "riding"
        print(f"{cell[0]} - {cell[1]} | {pick_mean:.2f} | {pick_excess:.2f} | "
              f"{ride_mean:.2f} | {ride_excess:.2f} | {stage}")

    print("\nCategory breakdown in focal cells")
    print("cell | category | orders | compliance_pct | mean_pick_minutes")
    for cell in FOCAL_CELLS:
        rows_by_category = defaultdict(list)
        for order in by_cell[cell]:
            rows_by_category[categories[order["category_id"]]].append(order)
        for category, rows in sorted(rows_by_category.items()):
            compliance = 100 * mean(o["within_10_min"] for o in rows)
            print(f"{cell[0]} - {cell[1]} | {category} | {len(rows)} | "
                  f"{compliance:.1f} | {mean(o['pick_minutes'] for o in rows):.2f}")

    koramangala = by_cell[("Koramangala-HSR", "Afternoon")]
    produce = [
        order for order in koramangala
        if categories[order["category_id"]] == "Fresh Produce"
    ]
    other_categories = [
        order for order in koramangala
        if categories[order["category_id"]] != "Fresh Produce"
    ]
    print("Koramangala-HSR - Afternoon Fresh Produce vs others mean pick: "
          f"{mean(o['pick_minutes'] for o in produce):.2f} vs "
          f"{mean(o['pick_minutes'] for o in other_categories):.2f}")

    print("\nEarly (weeks 1-2) vs late (weeks 7-8) by city")
    print("city | segment | orders | compliance_pct")
    for city in sorted({key[0] for key in by_city_week}):
        for label, weeks in (("early", (1, 2)), ("late", (7, 8))):
            rows = [
                order
                for week in weeks
                for order in by_city_week[(city, week)]
            ]
            print(f"{city} | {label} | {len(rows)} | "
                  f"{100 * mean(o['within_10_min'] for o in rows):.1f}")

    focal_ids = set(FOCAL_CELLS)
    print("\nEarly vs late by city, excluding the three focal cells")
    print("city | segment | orders | compliance_pct")
    for city in sorted({key[0] for key in by_city_week}):
        for label, weeks in (("early", (1, 2)), ("late", (7, 8))):
            rows = [
                order
                for week in weeks
                for order in by_city_week[(city, week)]
                if (cluster_name(order), order["day_part"]) not in focal_ids
            ]
            print(f"{city} | {label} | {len(rows)} | "
                  f"{100 * mean(o['within_10_min'] for o in rows):.1f}")

    deliveries = [order["delivery_minutes"] for order in orders]
    counts = Counter(deliveries)
    mode = min(value for value, count in counts.items() if count == max(counts.values()))
    print("\nDelivery distribution")
    print(f"min={min(deliveries)} max={max(deliveries)} mean={mean(deliveries):.2f} "
          f"median={median(deliveries):.0f} mode={mode} "
          f"stddev_pop={pstdev(deliveries):.2f}")


if __name__ == "__main__":
    main()
