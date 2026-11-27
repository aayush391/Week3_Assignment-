#Question 5 of week 3 Assignment 
raw_name = ' wireless MOUSE             '
raw_sku = 'sku-0017'
raw_price = '₹1,299.50'
raw_qty = ' 3 '
gst_rate = 18

name = raw_name.strip().title()

sku = raw_sku.strip().upper()

price = float(raw_price.replace('₹', '').replace(',', ''))

qty = int(raw_qty.strip())

subtotal = price * qty

gst = subtotal * gst_rate / 100

total = subtotal + gst

print("Name:", name)
print("SKU:", sku)
print("Price:", price)
print("Quantity:", qty)
print("Subtotal:", round(subtotal, 2))
print("GST:", round(gst, 2))
print("Total:", round(total, 2))

print(
    f"{name} | {sku} | {qty} x {price:,.2f} = {subtotal:,.2f} "
    f"| GST {gst:,.2f} | Total {total:,.2f}"
)


# Question 6 of Week 3 Assignment
cart = {'P1': 2, 'P2': 1, 'P3': 5}
cart['P5'] = 1
cart['P2'] += 3
removed_quantity = cart.pop('P3')
quantity_P9 = cart.get('P9', 0)
product_ids = sorted(cart.keys())
total_products = len(cart)
total_units = sum(cart.values())
highest_product = max(cart, key=cart.get)
print("Cart after steps 1-3:", cart)
print("Quantity removed:", removed_quantity)
print("Quantity of P9:", quantity_P9)
print("Product IDs:", product_ids)
print("Number of products:", total_products)
print("Total units:", total_units)
print("Product with highest quantity:", highest_product)


#Question 7 of Week 3 Assignment
crm_ids = ['C01', 'C02', 'C03', 'C02', 'C04', 'C07']
billing_ids = ['C02', 'C04', 'C05', 'C06', 'C04']
crm_unique = list(dict.fromkeys(crm_ids))
crm_set = set(crm_ids)
billing_set = set(billing_ids)
common_ids = sorted(crm_set & billing_set)
crm_only = sorted(crm_set - billing_set)
billing_only = sorted(billing_set - crm_set)
total_unique = len(crm_set | billing_set)

print("A. Unique CRM IDs:", crm_unique)
print("B. IDs in both systems:", common_ids)
print("C. IDs only in CRM:", crm_only)
print("D. IDs only in Billing:", billing_only)
print("E. Total different IDs:", total_unique)


#Question 8 of Week 3 Assignment
config = {
    'pipeline': 'daily_sales',

    'source': {
        'type': 'csv',
        'path': '/data/in/sales.csv',
        'delimiter': ','
    },

    'target': {
        'db': ('db.internal', 5432),
        'table': 'stage.sales'
    },

    'columns': ['order_id', 'store', 'amount'],

    'active': True
}
source_path = config['source']['path']
print("1. Source file path:", source_path)
host, port = config['target']['db']
print("2. Host:", host)
print("   Port:", port)
config['target']['table'] = 'stage.sales_v2'
print("3. Updated target table:", config['target']['table'])
config['columns'].append('sale_date')
print("4. Updated columns:", config['columns'])
amount_exists = 'amount' in config['columns']
discount_exists = 'discount' in config['columns']
print("5. Amount exists:", amount_exists)
print("   Discount exists:", discount_exists)
config['retries'] = 3
print("6. Retries:", config['retries'])
print("7. Top-level keys:", list(config.keys()))