CREATE TABLE tool (
  id   INT PRIMARY KEY,
  name VARCHAR(250) NOT NULL,
  job  VARCHAR(250) NOT NULL
);

INSERT INTO tool (id, name, job)
VALUES (1, 'Telegraf', 'Measures and sends'),
       (2, 'InfluxDB', 'Stores the values with their time'),
       (3, 'Grafana', 'Shows them');
