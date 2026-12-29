# Conduktor Console

Run Console locally to inspect Kafka records, trace an order across topics and see why a consumer falls behind. This repository contains Docker Compose examples for a [local demo](#get-started) and [your own Kafka cluster](#connect-your-own-kafka-cluster).

## Get started

With Docker Compose installed, run this in an empty directory. The [Quick Start](quick-start.yml) includes Redpanda, Schema Registry and the open-source [Kafka Workload Simulator](https://github.com/conduktor/kafka-workload-simulator). You can explore the cluster without an API key.

```sh
curl -fsSL https://releases.conduktor.io/quick-start -o docker-compose.yml &&
  docker compose up -d --wait
```

Open [localhost:8080](http://localhost:8080) and select **local-kafka**. The simulator continuously writes to eight topics and runs a Kafka consumer group.

### Watch consumer lag rise and fall

Open **Consumer groups** → **invoice-service**. The group processes one request per second. Checkout sends 80 requests in 42 seconds, then 60 over the next 126 seconds. Watch the group catch up before the next burst.

### Fix a failed invoice

1. In **Topics** → **invoices.dlq**, open a record and check its **Headers**. The `error` header explains why the consumer rejected the amount. Note the source topic, partition and offset, then copy the record key and JSON value.
2. Open **invoices.requested** → **Produce**. Paste the key and value. Change `"amount_cents": "1799"` to `"amount_cents": 1799` and produce the record.
3. Filter **invoices.issued** by the same key. The invoice appears when the consumer reaches your corrected request.

### Trace a payment retry

Find a `DECLINED` record in **payments.transactions** and filter by its Kafka key. The next attempt is `APPROVED`. Search for the same key in **orders.created** and **shipments.dispatched** to verify that two payment attempts produced one shipment. In **Schema registry**, compare versions 1 and 3 of `payments.transactions-value` to see how the Avro schema changed.

## Connect your own Kafka cluster

If the demo is running, stop it with `docker compose down` to free port 8080. In a separate directory, start [Console with no demo data](simple.yml).

```sh
curl -fsSL https://releases.conduktor.io/console -o docker-compose.yml &&
  docker compose up -d --wait
```

Open [localhost:8080](http://localhost:8080) and go to **Settings** → **Clusters** → **Add cluster**. Use broker addresses reachable from the Console container. See [Kafka cluster configuration](https://docs.conduktor.io/guide/conduktor-in-production/admin/configure-clusters) for authentication and Schema Registry settings.

## Ask and Conduktor Agents

Both examples pick up `ANTHROPIC_API_KEY` from your shell or a local `.env` file. After setting or changing the key, run `docker compose up -d --wait` again. If the key is missing, **Ask** shows the model setup instructions.

If Ask reports a connection error, check the key and connectivity to `https://api.anthropic.com`. To disable Ask, set `CDK_INTERACTIVEAGENTS_ENABLED` to `false` in the Compose file. To disable [agents](https://docs.conduktor.io/guide/conduktor-in-production/automate/agents/configure) too, set `CDK_ENABLE_AGENTS` to `false`.

## Stop or reset

Run `docker compose down` in the directory where you started Console. This keeps your data for the next run. To delete the local data, including Console settings, use `docker compose down -v`.

## More examples and help

- [Full stack](full-stack/README.md) includes Kafka, Gateway, Schema Registry Proxy and Keycloak. It requires a Conduktor license. Gateway also has a [separate quick start](https://www.conduktor.io/gateway/community-edition).
- [Kafka Data Generator](https://github.com/conduktor/kafka-data-generator) generates JSONL offline or produces your own traffic profiles without joining consumer groups.
- These examples use local development credentials. For production, see [deployment options](https://docs.conduktor.io/guide/conduktor-in-production), [SSO](https://docs.conduktor.io/guide/conduktor-in-production/admin/user-access/configure-sso) and [Console settings](https://docs.conduktor.io/guide/conduktor-in-production/deploy-artifacts/deploy-console/environment-variables).

[Documentation](https://docs.conduktor.io/guide/get-started) · [Release notes](https://www.conduktor.io/product-releases) · [Support](mailto:support@conduktor.io)
