--ユーザ
CREATE TABLE users(
  id INT  PRIMARY KEY,
  name VARCHAR(50),
  age INT,
  gender VARCHAR(10),
  created_at DATE
);

--商品
CREATE TABLE products(
  id INT PRIMARY KEY,
  product_name  VARCHAR(100),
  price INT
);

--注文
CREATE TABLE orders(
  id INT PRIMARY KEY,
  user_id INT,
  order_date DATE,
  FOREIGN KEY (user_id) REFERENCES users(id)
);

--注文明細
CREATE TABLE order_items(
  id INT PRIMARY KEY,
  order_id INT,
  product_id INT,
  quantity INT,
  FOREIGN KEY  (order_id) REFERENCES orders(id),
  FOREIGN KEY (product_id) REFERENCES products(id)
);

--ユーザ
INSERT INTO users(id, name, age, gender, created_at) VALUES
(1, "山田太郎", 28, "male", "2024-01-10"),
(2, "佐藤花子",35,"female","2024-03-15"),
(3,"鈴木次郎",42,"male","2023-08-20"),
(4,"田中美咲",23,"female","2022-11-05"),
(5,"高橋健一",30,"male","2024-06-01");

--商品
INSERT INTO products(id,product_name,price) VALUES
(1,"テレビ",50000),
(2,"冷蔵庫",70000),
(3,"電子レンジ",15000),
(4,"掃除機",20000),
(5,"炊飯器",18000);

--注文
INSERT INTO orders(id, user_id, order_date) VALUES
(1,1,"2024-05-01"),
(2,1,"2024-05-15"),
(3,2,"2024-06-01"),
(4,3,"2024-05-20"),
(5,4,"2024-06-03"),
(6,5,"2024-06-05");

--注文明細
INSERT INTO order_items(id,order_id,product_id,quantity) VALUES
(1,1,1,1), -- 山田がテレビを１台
(2,1,3,2), --山田が電子レンジを2台

(3,2,2,1), --山田が冷蔵庫を１台

(4,3,5,1), --佐藤が炊飯器を１台

(5,4,4,1), --鈴木が掃除機を１台
(6,4,3,1), --鈴木が電子レンジを１台

(7,5,2,1), --田中が冷蔵庫を１台

(8,6,1,1), --高橋がテレビを１台
(9,6,5,2); --高橋が炊飯器を2台

--設問１
select * from users;

--設問2
SELECT * FROM users WHERE YEAR(created_at) = 2024;

--設問３
SELECT * FROM users WHERE age < 30 AND gender = "female";

--設問４
SELECT product_name, price FROM products;

--設問５
SELECT users.name, orders.order_date FROM orders JOIN users ON orders.user_id = users.id;

--設問６
SELECT products.product_name, 
order_items.quantity,
products.price,
(order_items.quantity * products.price) AS total
FROM order_items JOIN products ON order_items.product_id = products.id;

--設問７
SELECT users.name,
COUNT(orders.id) AS order_count
FROM users JOIN orders ON users.id = orders.user_id
GROUP BY  users.id, users.name;

--設問８
SELECT users.name,
SUM(products.price * order_items.quantity) AS total_spent
FROM users JOIN orders ON users.id = orders.user_id
JOIN order_items ON orders.id = order_items.order_id
JOIN products ON order_items.product_id = products.id
GROUP BY users.id, users.name;

--設問９
SELECT users.name,
SUM(products.price * order_items.quantity) AS order_total
FROM orders
JOIN users ON orders.user_id = users.id
JOIN order_items ON orders.id = order_items.order_id
JOIN products ON order_items.product_id = products.id
GROUP BY orders.id, users.name
ORDER BY order_total DESC
LIMIT 1;

--設問１０
SELECT products.product_name,
SUM(order_items.quantity) AS total_quantity
FROM order_items JOIN products ON order_items.product_id = products.id
GROUP BY products.id, products.product_name;

--設問１１
SELECT users.name
FROM users
LEFT JOIN orders ON orders.user_id = users.id
WHERE orders.id IS NULL;

--設問１２
SELECT order_id
FROM order_items
GROUP BY order_id
HAVING COUNT(DISTINCT product_id) >= 2;

--設問１３
SELECT DISTINCT users.name
FROM users 
JOIN orders ON users.id = orders.user_id
JOIN order_items ON orders.id = order_items.order_id
JOIN products ON order_items.product_id = products.id
WHERE products.product_name = "テレビ";

--設問１４
SELECT orders.order_date, users.name, products.product_name, order_items.quantity, (products.price * order_items.quantity)
FROM orders
JOIN users ON orders.user_id = users.id
JOIN order_items ON orders.id = order_items.order_id
JOIN products ON order_items.product_id = products.id
ORDER BY orders.id, products.product_name;

--設問１５
SELECT products.product_name,
SUM(order_items.quantity) AS total_quantity
FROM products
JOIN order_items ON products.id = order_items.product_id
GROUP BY order_items.product_id
ORDER BY total_quantity DESC
LIMIt 1;

--設問１６
SELECT 
  MONTH(order_date) AS m,
  COUNT(*) AS order_count
FROM orders
GROUP BY MONTH(order_date)
ORDER BY m;

--設問１７
SELECT 
products.product_name
FROM products
LEFT JOIN order_items ON products.id = order_items.product_id
WHERE  order_items.product_id IS NULL;

--設問１８
CREATE INDEX idx_product_id ON order_items(product_id);

--設問１９
SELECT 
  u.name,
  ROUND(AVG(order_total)) AS avg_expense
FROM (
  SELECT 
    o.user_id,
    o.id AS order_id,
    SUM(p.price * oi.quantity) AS order_total
  FROM orders o
  JOIN order_items oi ON o.id = oi.order_id
  JOIN products p ON oi.product_id = p.id
  GROUP BY o.id, o.user_id
) AS order_totals
JOIN users u ON order_totals.user_id = u.id
GROUP BY u.id, u.name;

--設問２０
SELECT users.name,
orders.order_date
FROM orders
JOIN users ON orders.user_id = users.id
WHERE orders.order_date = (
  SELECT MAX(o2.order_date)
  FROM orders o2
  WHERE o2.user_id = orders.user_id
);

--設問２１
INSERT INTO users (id, name, age, gender, created_at)
VALUES (6, "中村 愛", 25, "female", "2025-06-01");

--設問２２
INSERT INTO products (id, product_name, price)
VALUES (6, "エアコン", 60000);

--設問２３
INSERT INTO orders (id, user_id, order_date)
VALUES(10, 1, "2025-06-10");

--設問２４
INSERT INTO order_items (id, order_id,product_id,quantity)
VALUES(10,10,6,1); --注文ID10,商品ID6,数量1

--設問２５
  UPDATE users
  SET age = 24
  WHERE id = 4;

  --設問２６
  UPDATE products
  SET price = price * 1.1;

  --設問２７
  UPDATE orders
  SET order_date = "2024-05-01"
  WHERE order_date < "2024-05-01";

  --設問２８
  DELETE FROM users
  WHERE id = 5;

  --設問２９
  DELETE FROM order_items
  WHERE order_id = 5;

  --設問３０
DELETE FROM products
WHERE id IN (
  SELECT id FROM (
    SELECT products.id
    FROM products
    LEFT JOIN order_items ON products.id = order_items.product_id
    WHERE order_items.product_id IS NULL
  ) AS temp
);