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

Choose one of the commands below, then open [Console at localhost:8080](http://localhost:8080). Docker Compose pulls the configuration from [Docker Hub](https://hub.docker.com/r/conduktor/demo/tags).

### Start with a local Kafka cluster

```sh
docker compose -f oci://conduktor/demo up -d --wait
```

The [Quick Start](quick-start.yml) connects Console to Redpanda and its built-in Schema Registry. [Kafka Workload Simulator](https://github.com/conduktor/kafka-workload-simulator) generates traffic on the `local-kafka` cluster. Connect Kafka clients on your machine to `127.0.0.1:19092` and Schema Registry to `http://127.0.0.1:18081`.

### Connect your own Kafka cluster

The [Console-only configuration](simple.yml) starts Console, PostgreSQL and monitoring. If the demo is running, stop it first with `docker compose -f oci://conduktor/demo down` to free port 8080.

```sh
docker compose -f oci://conduktor/demo:console up -d --wait
```

In Console, open **Settings** → **Clusters** → **Add cluster**. Use broker addresses reachable from the Console container. See [Kafka cluster configuration](https://docs.conduktor.io/guide/conduktor-in-production/admin/configure-clusters) for authentication and Schema Registry settings.

## Ask and Conduktor Agents

[Ask Conduktor](https://docs.conduktor.io/guide/conduktor-in-production/automate/agents/ask) answers questions about the cluster or topic you have open. [Conduktor Agents](https://docs.conduktor.io/guide/conduktor-in-production/automate/agents) run tasks in the background.

You can explore Console without a model. To use Ask or Agents, [connect a model](https://docs.conduktor.io/guide/conduktor-in-production/automate/agents/configure#connect-a-model) from Anthropic, Amazon Bedrock or an OpenAI-compatible endpoint. Both features can use the same connection.

If you use Anthropic, export `ANTHROPIC_API_KEY` in your shell and rerun the start command you chose above.

![Ask Conduktor identifies two Kafka consumer groups with lag and shows which one is catching up](https://docs.conduktor.io/images/ask-panel-answer.png)

## Manage the installation

Run the same start command again to apply updates. Compose reuses the project and its volumes. For the Console-only setup, replace `conduktor/demo` with `conduktor/demo:console` in these commands.

```sh
docker compose -f oci://conduktor/demo ps
docker compose -f oci://conduktor/demo logs -f conduktor-console
docker compose -f oci://conduktor/demo down
```

`down` keeps your data. Add `-v` only if you want to delete the local data and Console settings.

<details>
<summary>Customize ports or use a Compose file</summary>

If your version of Compose doesn't support `oci://` or you need different ports, save the [demo](https://releases.conduktor.io/quick-start) or [Console-only](https://releases.conduktor.io/console) file as `compose.yaml` in an empty directory. You can set `CONDUKTOR_CONSOLE_PORT` in a `.env` file there. The demo also reads `CONDUKTOR_KAFKA_PORT` and `CONDUKTOR_SCHEMA_REGISTRY_PORT`.

Run `docker compose up -d --wait` and `docker compose down` from that directory. If you already installed from a file, keep using that directory to reuse its volumes. The Docker Hub commands create separate projects.

To keep your PostgreSQL 14 data, [dump and restore your databases](https://www.postgresql.org/docs/18/upgrading.html#UPGRADING-VIA-PGDUMPALL) into fresh PostgreSQL 18 volumes before starting Console.

</details>

For production, see [deployment options](https://docs.conduktor.io/guide/conduktor-in-production), [Helm charts](https://github.com/conduktor/conduktor-public-charts), [SSO](https://docs.conduktor.io/guide/conduktor-in-production/admin/user-access/configure-sso) and [environment variables](https://docs.conduktor.io/guide/conduktor-in-production/deploy-artifacts/deploy-console/environment-variables).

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
