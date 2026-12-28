import random, json, datetime as dt
random.seed(2027)
out=[]
w=out.append
w("""-- ShopLens sample database for "Cracking SQL 2027" (PostgreSQL 16)
DROP TABLE IF EXISTS events, order_items, orders, products, customers, employees CASCADE;

CREATE TABLE customers (
  customer_id  INT PRIMARY KEY,
  first_name   TEXT NOT NULL,
  last_name    TEXT NOT NULL,
  email        TEXT,
  city         TEXT,
  country      TEXT NOT NULL,
  segment      TEXT NOT NULL CHECK (segment IN ('consumer','smb','enterprise')),
  signup_date  DATE NOT NULL,
  referred_by  INT REFERENCES customers(customer_id)
);

CREATE TABLE products (
  product_id    INT PRIMARY KEY,
  product_name  TEXT NOT NULL,
  category      TEXT NOT NULL,
  unit_price    NUMERIC(10,2) NOT NULL CHECK (unit_price > 0),
  launched_on   DATE NOT NULL,
  discontinued  BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE orders (
  order_id     INT PRIMARY KEY,
  customer_id  INT NOT NULL REFERENCES customers(customer_id),
  order_date   TIMESTAMP NOT NULL,
  status       TEXT NOT NULL CHECK (status IN ('pending','shipped','delivered','returned','cancelled')),
  channel      TEXT NOT NULL CHECK (channel IN ('web','app','store')),
  discount     NUMERIC(4,2)
);

CREATE TABLE order_items (
  order_id    INT REFERENCES orders(order_id),
  line_no     INT,
  product_id  INT NOT NULL REFERENCES products(product_id),
  quantity    INT NOT NULL CHECK (quantity > 0),
  unit_price  NUMERIC(10,2) NOT NULL,
  PRIMARY KEY (order_id, line_no)
);

CREATE TABLE employees (
  employee_id  INT PRIMARY KEY,
  full_name    TEXT NOT NULL,
  title        TEXT NOT NULL,
  department   TEXT NOT NULL,
  manager_id   INT REFERENCES employees(employee_id),
  hire_date    DATE NOT NULL,
  salary       NUMERIC(10,2) NOT NULL
);

CREATE TABLE events (
  event_id    INT PRIMARY KEY,
  customer_id INT NOT NULL REFERENCES customers(customer_id),
  event_type  TEXT NOT NULL,
  event_time  TIMESTAMP NOT NULL,
  properties  JSONB
);
""")
cust=[
(1,'Ava','Nguyen',' Ava.Nguyen@Mail.com','Seattle','USA','consumer','2025-01-14',None),
(2,'Liam','Okafor','liam.okafor@corp.io','Lagos','Nigeria','enterprise','2025-02-03',None),
(3,'Sofia','Rossi','sofia.rossi@mail.com','Milan','Italy','smb','2025-02-20',1),
(4,'Noah','Kim','NOAH.KIM@MAIL.COM ','Seoul','South Korea','consumer','2025-03-11',None),
(5,'Maya','Patel','maya.patel@corp.io','Austin','USA','enterprise','2025-04-02',2),
(6,'Lucas','Silva',None,'Sao Paulo','Brazil','consumer','2025-04-18',3),
(7,'Emma','Muller','emma.muller@mail.de','Berlin','Germany','smb','2025-05-09',None),
(8,'Ethan','Brown','ethan.brown@mail.com',None,'USA','consumer','2025-06-21',5),
(9,'Zara','Haddad','zara.haddad@corp.io','Dubai','UAE','enterprise','2025-07-30',None),
(10,'Kenji','Sato','kenji.sato@mail.jp','Tokyo','Japan','smb','2025-09-05',7),
(11,'Chloe','Martin','chloe.martin@mail.fr','Paris','France','consumer','2025-11-12',None),
(12,'Omar','Farouk','omar.farouk@mail.com','Cairo','Egypt','consumer','2026-01-08',9),
]
def q(v):
    if v is None: return 'NULL'
    if isinstance(v,bool): return 'TRUE' if v else 'FALSE'
    if isinstance(v,(int,float)): return str(v)
    return "'"+str(v).replace("'","''")+"'"
w("INSERT INTO customers VALUES")
w(",\n".join("  ("+", ".join(q(x) for x in r)+")" for r in cust)+";\n")
prod=[
(101,'Aurora Laptop 14','Computers',1299.00,'2024-09-01',False),
(102,'Nimbus Laptop 16','Computers',1899.00,'2025-03-15',False),
(103,'Pulse Earbuds','Audio',149.00,'2024-05-10',False),
(104,'Echo Studio Headphones','Audio',349.00,'2023-11-20',True),
(105,'Vista 27 Monitor','Displays',429.00,'2024-02-01',False),
(106,'Vista 32 Curved Monitor','Displays',689.00,'2025-06-01',False),
(107,'Glide Mouse','Accessories',59.00,'2023-08-15',False),
(108,'Forge Mechanical Keyboard','Accessories',139.00,'2024-10-05',False),
(109,'Dock Pro USB-C Hub','Accessories',89.00,'2025-01-20',False),
(110,'Orbit Webcam 4K','Video',199.00,'2026-02-10',False),
]
w("INSERT INTO products VALUES")
w(",\n".join("  ("+", ".join(q(x) for x in r)+")" for r in prod)+";\n")
# orders
orders=[];items=[]
custs_with_orders=[1,2,3,4,5,6,7,8,9,10,12]  # 11 has none
oid=1000
statuses=['delivered']*6+['shipped']*2+['returned','cancelled','pending']
start=dt.datetime(2026,1,3,9,0)
for i in range(30):
    oid+=1
    c=custs_with_orders[i%len(custs_with_orders)] if i<11 else random.choice([1,2,2,5,5,9,3,7,4,10,12])
    d=start+dt.timedelta(days=i*11+random.randint(0,6),hours=random.randint(0,12),minutes=random.choice([0,15,30,45]))
    st=random.choice(statuses)
    ch=random.choice(['web','web','app','app','store'])
    disc=random.choice([None,None,None,0.05,0.10,0.15])
    orders.append((oid,c,d.strftime('%Y-%m-%d %H:%M:00'),st,ch,disc))
    n=random.choice([1,1,2,2,3])
    pids=random.sample([101,102,103,104,105,106,107,108,109],n)  # 110 never ordered
    for ln,p in enumerate(pids,1):
        price=[x for x in prod if x[0]==p][0][3]
        items.append((oid,ln,p,random.choice([1,1,1,2,3]),price))
w("INSERT INTO orders VALUES")
w(",\n".join("  ("+", ".join(q(x) for x in r)+")" for r in orders)+";\n")
w("INSERT INTO order_items VALUES")
w(",\n".join("  ("+", ".join(q(x) for x in r)+")" for r in items)+";\n")
emp=[
(1,'Grace Hopper','CEO','Executive',None,'2019-01-07',310000),
(2,'Alan Chen','VP Engineering','Engineering',1,'2019-06-03',245000),
(3,'Priya Raman','VP Sales','Sales',1,'2020-02-17',230000),
(4,'Diego Torres','Engineering Manager','Engineering',2,'2020-09-14',190000),
(5,'Hana Yamada','Senior Data Analyst','Analytics',2,'2021-04-05',152000),
(6,'Marcus Lee','Software Engineer','Engineering',4,'2022-01-10',148000),
(7,'Fatima Zahra','Software Engineer','Engineering',4,'2023-03-20',141000),
(8,'Oliver Grant','Account Executive','Sales',3,'2021-11-01',118000),
(9,'Nadia Ivanova','Account Executive','Sales',3,'2024-05-13',109000),
(10,'Samuel Ade','Data Analyst','Analytics',5,'2025-02-24',98000),
]
w("INSERT INTO employees VALUES")
w(",\n".join("  ("+", ".join(q(x) for x in r)+")" for r in emp)+";\n")
ev=[];eid=0
base=dt.datetime(2026,11,2,8,0)
for c in [1,2,3,5,8]:
    t=base+dt.timedelta(hours=c*3)
    for s in range(random.choice([2,3])):
        for e in ['page_view','search','page_view','add_to_cart','purchase'][:random.choice([2,3,4,5])]:
            eid+=1
            props={'page':random.choice(['/home','/laptops','/audio','/cart']),'device':random.choice(['mobile','desktop'])}
            if e=='search': props={'query':random.choice(['laptop','earbuds','monitor 4k']),'device':props['device']}
            if e=='purchase': props['amount']=random.choice([149,429,1299])
            ev.append((eid,c,e,t.strftime('%Y-%m-%d %H:%M:%S'),json.dumps(props)))
            t+=dt.timedelta(minutes=random.choice([1,2,4,7,12]))
        t+=dt.timedelta(minutes=random.choice([45,90,180]))
w("INSERT INTO events VALUES")
w(",\n".join("  ("+", ".join(q(x) for x in r)+")" for r in ev)+";\n")
open('db/shoplens.sql','w').write("\n".join(out))
print(len(orders),len(items),len(ev))
