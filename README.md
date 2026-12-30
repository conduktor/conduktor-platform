<h1 align="center">
  <a name="readme-top" id="readme-top"><img src="https://www.conduktor.io/icon.svg" width="24" height="24" alt="" /></a>
  Conduktor Console
</h1>

<p align="center">
    <a href="https://docs.conduktor.io/"><strong>Explore the docs »</strong></a>
    <br />
    <br />
    <a href="https://www.conduktor.io/changelog"><img alt="GitHub Release" src="https://img.shields.io/docker/v/conduktor/conduktor-console?sort=semver&color=BCFE68"></a>
    ·
    <a href="https://conduktor.io/"><img src="https://img.shields.io/badge/Website-conduktor.io-192A4E?color=BCFE68" alt="Scale Data Streaming With Security and Control"></a>
    ·
    <a href="https://x.com/getconduktor"><img alt="Follow @getconduktor on X" src="https://img.shields.io/twitter/follow/getconduktor?color=BCFE68"></a>
    ·
    <a href="https://www.conduktor.io/slack"><img src="https://img.shields.io/badge/Slack-Join%20Community-BCFE68?logo=slack" alt="Slack"></a>
</p>

**Turn the Kafka clusters you already run into a self-service platform for developers and AI agents.**

Application teams can discover event streams across clusters, get access directly from the teams that publish them, and troubleshoot their own applications in production.

Platform engineers define [ownership and policies as code](https://docs.conduktor.io/guide/use-cases/self-service). Teams can create their own topics, manage their schemas and decide which applications can consume their events.

Work from your browser, automate changes through Git, or connect AI agents through [MCP](https://docs.conduktor.io/guide/conduktor-in-production/automate/mcp) with their own identities and permissions.

Self-hosted. Works with Apache Kafka, Confluent Cloud, Amazon MSK, Redpanda and other Kafka-compatible platforms.

![Conduktor Console showing records in orders.created alongside suggested questions and agent tasks in Ask Conduktor](https://www.conduktor.io/assets/images/releases/december-2026-ask-console.webp)

## Get started

Run Console locally with live Kafka traffic and evolving Avro schemas. Compare consumer lag across groups, inspect a hot partition or find duplicate records. No existing Kafka cluster required.

Choose one configuration and run its commands in an empty directory with Docker Compose installed. Open [http://localhost:8080](http://localhost:8080) once Console starts.

Already running PostgreSQL 14? [Back up your databases before upgrading](#upgrade-from-postgresql-14).

### Start with a local Kafka cluster

The [Quick Start](quick-start.yml) includes Console, Redpanda, Schema Registry and [Kafka Workload Simulator](https://github.com/conduktor/kafka-workload-simulator). Console connects to `local-kafka` automatically.

```sh
curl -fsSL https://releases.conduktor.io/quick-start -o docker-compose.yml &&
  docker compose up -d --wait
```

Docker binds the published ports to `127.0.0.1`. Use `localhost:19092` for Kafka and `http://localhost:18081` for Schema Registry. To run a second stack, use a different directory and set `CONDUKTOR_CONSOLE_PORT`, `CONDUKTOR_KAFKA_PORT` and `CONDUKTOR_SCHEMA_REGISTRY_PORT` in its `.env` file.

### Connect your own Kafka cluster

The [Console-only configuration](simple.yml) starts Console, PostgreSQL and monitoring. To switch from the Quick Start, run `docker compose down` in its directory to free port 8080. Use a separate directory for this configuration.

```sh
curl -fsSL https://releases.conduktor.io/console -o docker-compose.yml &&
  docker compose up -d --wait
```

In Console, open **Settings** → **Clusters** → **Add cluster**. Use broker addresses reachable from the Console container. See [Kafka cluster configuration](https://docs.conduktor.io/guide/conduktor-in-production/admin/configure-clusters) for authentication and Schema Registry settings.

## Ask and Conduktor Agents

[Ask Conduktor](https://docs.conduktor.io/guide/conduktor-in-production/automate/agents/ask) answers questions about the cluster or topic you have open. [Conduktor Agents](https://docs.conduktor.io/guide/conduktor-in-production/automate/agents/configure) run tasks in the background. Both use the same model connection.

Console starts without an API key. To use Anthropic, set `ANTHROPIC_API_KEY` in your shell or in a `.env` file next to `docker-compose.yml`, then run `docker compose up -d --wait`.

![Ask Conduktor identifies two Kafka consumer groups with lag and shows which one is catching up](https://docs.conduktor.io/images/ask-panel-answer.png)

## Manage the installation

```sh
docker compose ps                         # Check service status
docker compose logs -f conduktor-console  # Follow Console logs
docker compose down                       # Stop the stack and keep your data
```

To delete local data and Console settings, run `docker compose down -v`.

For production, see [deployment options](https://docs.conduktor.io/guide/conduktor-in-production), [Helm charts](https://github.com/conduktor/conduktor-public-charts), [SSO](https://docs.conduktor.io/guide/conduktor-in-production/admin/user-access/configure-sso) and [environment variables](https://docs.conduktor.io/guide/conduktor-in-production/deploy-artifacts/deploy-console/environment-variables).

### Upgrade from PostgreSQL 14

New installations use PostgreSQL 18. A PostgreSQL 14 volume needs a [dump and restore](https://www.postgresql.org/support/versioning/). Keep the old volumes and Compose file until you verify the upgrade. Never run `down -v` during the migration.

<details>
<summary>Move an existing local installation to PostgreSQL 18</summary>

Use the same directory and Compose project name throughout. These commands assume the original service names and a running PostgreSQL 14 database. If you already replaced the file, restore [the PostgreSQL 14 version of your stack](https://github.com/conduktor/conduktor-platform/tree/f666fb00b1619b8e79ecf6131ad870d01c024879) and start it first.

1. Stop Console and back up its database. Use a new, private directory for the dumps. For the Quick Start, also back up the SQL database. Skip the commands that mention `postgresql-2` on the other stacks.

   ```sh
   mkdir -m 700 pg14-backup &&
     docker compose stop conduktor-console &&
     docker compose exec -T postgresql pg_dump -U conduktor -Fc conduktor-console > pg14-backup/console.dump
   ```

   ```sh
   docker compose exec -T postgresql-2 pg_dump -U conduktor -Fc conduktor-sql > pg14-backup/sql.dump
   ```

2. After the dumps succeed, run `docker compose down`. Save a copy of the old Compose file and replace it with the new version of the same stack. Add these volume names to `docker-compose.override.yml` next to `docker-compose.yml`. Only the Quick Start needs the second entry. Keep this override for future starts. It directs PostgreSQL 18 to fresh volumes while Kafka and Console keep their existing volumes.

   ```yaml
   volumes:
     pg_data:
       name: ${COMPOSE_PROJECT_NAME}_pg_data_18
     pg_data_sql:
       name: ${COMPOSE_PROJECT_NAME}_pg_data_sql_18
   ```

3. Start only the databases and restore each dump once. Compose loads the override automatically when you run the commands without `-f`.

   ```sh
   docker compose up -d --wait postgresql &&
     docker compose exec -T postgresql pg_restore -U conduktor -d conduktor-console --single-transaction < pg14-backup/console.dump
   ```

   ```sh
   docker compose up -d --wait postgresql-2 &&
     docker compose exec -T postgresql-2 pg_restore -U conduktor -d conduktor-sql --single-transaction < pg14-backup/sql.dump
   ```

4. After all restores succeed, run `docker compose up -d --wait` and check your settings in Console. To roll back, run `docker compose down`, restore the old Compose file and remove the volume overrides you added. Then run `docker compose up -d --wait` to use the original databases. Changes made on PostgreSQL 18 stay on its volumes.

</details>

## Conduktor Gateway

[Conduktor Gateway](https://www.conduktor.io/gateway) is a Kafka proxy that sits between your clients and brokers. Point `bootstrap.servers` at Gateway to apply rules to Kafka traffic without changing application code.

- [Virtual clusters](https://docs.conduktor.io/guide/conduktor-concepts/virtual-clusters) isolate each team's topics and consumer groups on shared brokers.
- [Interceptors](https://docs.conduktor.io/guide/conduktor-concepts/interceptors) can reject invalid records before Kafka stores them or [mask sensitive fields](https://docs.conduktor.io/guide/use-cases/kafka-encryption#masking) as consumers read them.
- [Topic views](https://github.com/conduktor/gateway-topic-views-demo) use SQL to filter records and select fields at read time without storing a second copy of the data.

The [Gateway quick start](https://github.com/conduktor/gateway-community-quickstart) shows how clients can reach private Kafka brokers across networks. To run Console and Gateway together, use the [full stack](full-stack/README.md) with Kafka, Schema Registry Proxy and Keycloak.

## Developer tools and examples

- Manage Kafka resources with the [Conduktor CLI](https://github.com/conduktor/ctl) or [Terraform provider](https://github.com/conduktor/terraform-provider-conduktor). Edit manifests in [VS Code or Zed](https://github.com/conduktor/conduktor-language-tools).
- Try the [self-service quick start](https://github.com/conduktor/self-service-getting-started) or use the [GitOps template](https://github.com/conduktor/self-service-template) to manage topic ownership and policies in Git.
- Query Console from your coding assistant with [Kafka MCP](https://github.com/conduktor/kafka-mcp). Install [Conduktor Agent Skills](https://github.com/conduktor/skills) for deployment and configuration.
- Run a single broker or a three-broker cluster locally with [Kafka Stack for Docker Compose](https://github.com/conduktor/kafka-stack-docker-compose).
- Build traffic profiles with [Kafka Data Generator](https://github.com/conduktor/kafka-data-generator) or run producers and consumer groups together with [Kafka Workload Simulator](https://github.com/conduktor/kafka-workload-simulator).

## Get involved

Join the [Conduktor community on Slack](https://www.conduktor.io/slack) or [report an issue with these Compose files](https://github.com/conduktor/conduktor-platform/issues).

- Read the [Conduktor blog](https://www.conduktor.io/blog) ([RSS](https://www.conduktor.io/blog/feed.xml)) or follow the [Apache Kafka course](https://www.conduktor.io/kafka).
- Suggest a library or tool for [Awesome Kafka](https://github.com/conduktor/awesome-kafka) or a connector for [Awesome Kafka Connect](https://github.com/conduktor/awesome-kafka-connect).
- Follow Conduktor on [GitHub](https://github.com/conduktor), [LinkedIn](https://www.linkedin.com/company/conduktor/), [YouTube](https://www.youtube.com/channel/UCTr4J1unmW5QKJ14M6aPYdQ) and [X](https://x.com/getconduktor).

[Documentation](https://docs.conduktor.io/guide/get-started) · [Release notes](https://www.conduktor.io/product-releases) · [Support](mailto:support@conduktor.io) · [Careers](https://www.conduktor.io/careers)
