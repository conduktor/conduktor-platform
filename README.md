<a name="readme-top" id="readme-top"></a>

<p align="center">
  <img src="https://raw.githubusercontent.com/conduktor/conduktor.io-public/main/logo/transparent.png" width="256px" />
</p>
<h1 align="center">
    <strong>Conduktor Console</strong>
</h1>

<p align="center">
    <a href="https://docs.conduktor.io/"><strong>Explore the docs »</strong></a>
    <br />
    <br />
    <a href="https://www.conduktor.io/changelog"><img alt="GitHub Release" src="https://img.shields.io/docker/v/conduktor/conduktor-console?sort=semver&color=BCFE68"></a>
    ·
    <a href="https://conduktor.io/"><img src="https://img.shields.io/badge/Website-conduktor.io-192A4E?color=BCFE68" alt="Scale Data Streaming With Security and Control"></a>
    ·
    <a href="https://twitter.com/getconduktor"><img alt="X (formerly Twitter) Follow" src="https://img.shields.io/twitter/follow/getconduktor?color=BCFE68"></a>
    ·
    <a href="https://conduktor.io/slack"><img src="https://img.shields.io/badge/Slack-Join%20Community-BCFE68?logo=slack" alt="Slack"></a>
</p>

Conduktor Console is a web interface for Apache Kafka. Use Docker Compose to run it with a local Kafka cluster or connect it to an existing one.

![Conduktor Console showing records in orders.created alongside suggested questions and agent tasks in Ask Conduktor](https://www.conduktor.io/assets/images/releases/december-2026-ask-console.webp)

## Get started

Choose one configuration and run its commands in an empty directory with Docker Compose installed. Open [http://localhost:8080](http://localhost:8080) once Console starts.

### Start with a local Kafka cluster

The [Quick Start](quick-start.yml) includes Console, Redpanda, Schema Registry and [Kafka Workload Simulator](https://github.com/conduktor/kafka-workload-simulator). Console connects to `local-kafka` automatically.

```sh
curl -fsSL https://releases.conduktor.io/quick-start -o docker-compose.yml &&
  docker compose up -d --wait
```

For clients running on your host, use `localhost:19092` for Kafka and `http://localhost:18081` for Schema Registry.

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

## Other deployments

- [Full stack](full-stack/README.md) includes Kafka, Gateway, Schema Registry Proxy and Keycloak. It requires a Conduktor license. Gateway also has a [separate quick start](https://www.conduktor.io/gateway/community-edition).
- For production, see [deployment options](https://docs.conduktor.io/guide/conduktor-in-production), [SSO](https://docs.conduktor.io/guide/conduktor-in-production/admin/user-access/configure-sso) and [environment variables](https://docs.conduktor.io/guide/conduktor-in-production/deploy-artifacts/deploy-console/environment-variables).

[Documentation](https://docs.conduktor.io/guide/get-started) · [Release notes](https://www.conduktor.io/product-releases) · [Support](mailto:support@conduktor.io)
