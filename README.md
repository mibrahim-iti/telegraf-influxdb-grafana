# Telegraf, InfluxDB and Grafana

A small monitoring stack that you can start with two commands. It answers one question that is easy to forget: **what do you lose when you measure less often?**

Three agents measure the same machine, every 2, 5 and 10 seconds. A dashboard shows them side by side, so you can see which short peaks the slow agent misses,
and how many values the fast one costs.

![Three short peaks of CPU use, seen by three agents](docs/cpu-peak.png)

The picture shows the same work three times: all processor cores busy for three seconds. In the empty part, the stack was stopped.

| Agent | First time | Second time | Third time | Values it stores per minute |
|---|---|---|---|---|
| Every 2 seconds | 100% | 98% | 78% | 30 |
| Every 5 seconds | 37% | 60% | 49% | 12 |
| Every 10 seconds | 30% | 30% | 30% | 6 |

No agent measured wrong. Telegraf stores the average since its last measurement, and 3 busy seconds out of 10 are 30%. But the slow agent can't tell "3 seconds
at 100%" from "10 seconds at 30%".

The faster agents come closer, but they give a different answer each time. It depends on where the work falls between two of their measurements.

```mermaid
flowchart LR
  subgraph agents [Telegraf]
    a2[every 2 s]
    a5[every 5 s]
    a10[every 10 s]
    apg[database agent]
  end
  a2 & a5 & a10 & apg --> influx[(InfluxDB)]
  postgres[(PostgreSQL)] --> apg
  influx --> grafana[Grafana]
  postgres --> grafana
```

## Start

You need Docker with Compose.

```bash
scripts/setup.sh
docker compose up -d
```

`setup.sh` creates `.env` with your own random passwords. Then open http://localhost:3000 and sign in as `admin`. This shows your password:

```bash
grep GRAFANA_PASSWORD .env
```

The first values arrive after a few seconds. To see a difference between the agents, keep all processor cores busy for three seconds:

```bash
scripts/make-peak.sh
```

Now look at **CPU in use** on the dashboard **System**: the fast agent shows a high peak, and the slow one shows a much lower one.

## What you see

| Dashboard | Shows |
|---|---|
| **System** | CPU, memory, load and context switches of the three agents, and how many values each one stores |
| **PostgreSQL** | Connections, commits, returned rows and reads from memory, and a table that Grafana reads directly from the database |

With Docker Desktop on a Mac or on Windows, the numbers belong to the virtual machine of Docker, not to your computer.

## How it is built

| Path | What it does |
|---|---|
| `compose.yaml` | All services, with a fixed version for each image |
| `telegraf/telegraf.conf` | What all agents share: the interval and the address of InfluxDB |
| `telegraf/system.conf`, `telegraf/postgres.conf` | What an agent measures |
| `grafana/provisioning` | The two data sources and the place of the dashboards, so you don't click anything together |
| `grafana/dashboards` | The dashboards as files. A change in the browser is lost unless you export it to these files |
| `docs` | The picture above |
| `scripts/make-peak.sh` | Keeps all processor cores busy for three seconds |
| `scripts/check.sh` | Checks that each agent delivers values and that Grafana can read them. GitHub runs it for each change |

To add an agent, copy the service `telegraf-5s` in `compose.yaml` and give it another `hostname` and interval.

## Stop

```bash
docker compose down
```

The values stay. With `docker compose down --volumes` they are deleted too. Do that also when you want new passwords: the databases read them only at their
first start.

## Update

A new main version of PostgreSQL can't read the data of the old one, so the container `postgres` stops with an error, and Grafana doesn't start. The data here
is only a small demo table. Delete it, and the next start creates it again:

```bash
docker compose down
docker volume rm telegraf-influxdb-grafana_postgres-data
docker compose up -d
```

## Not for production

It's a demo for your own computer. The ports are open only for your computer, and there is no TLS. All agents and Grafana use the admin token of InfluxDB; a
real setup gives each one its own token with only the rights it needs.

## License

The code is free to use under the [Apache License 2.0](LICENSE).
