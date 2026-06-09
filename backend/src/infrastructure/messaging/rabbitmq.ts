import amqp, { type Channel, type ChannelModel } from "amqplib";
import { MessageEventModel } from "../../modules/analytics/message-event.model";

let connection: ChannelModel | null = null;
let channel: Channel | null = null;
let consumerStarted = false;

const DEFAULT_EXCHANGE = "agrotech.events";
const DEFAULT_TYPE = "topic";
const DEFAULT_QUEUE = "agrotech.analytics.events";
const DEFAULT_BINDING_KEY = "analytics.#";

function buildRabbitUrl(): string | null {
  if (process.env.RABBITMQ_URL) {
    return process.env.RABBITMQ_URL;
  }

  const host = process.env.RABBITMQ_HOST;
  if (!host) return null;

  const port = process.env.RABBITMQ_PORT || "5672";
  const user = encodeURIComponent(process.env.RABBITMQ_USER || "guest");
  const pass = encodeURIComponent(process.env.RABBITMQ_PASS || "guest");
  const vhost = process.env.RABBITMQ_VHOST ? `/${encodeURIComponent(process.env.RABBITMQ_VHOST)}` : "";
  return `amqp://${user}:${pass}@${host}:${port}${vhost}`;
}

export async function initRabbitMQ(): Promise<void> {
  const url = buildRabbitUrl();
  if (!url) {
    return;
  }

  if (connection && channel) {
    return;
  }

  connection = await amqp.connect(url);
  channel = await connection.createChannel();

  await channel.assertExchange(
    process.env.RABBITMQ_EXCHANGE || DEFAULT_EXCHANGE,
    DEFAULT_TYPE,
    { durable: true },
  );

  const queue = process.env.RABBITMQ_QUEUE || DEFAULT_QUEUE;
  const bindingKey = process.env.RABBITMQ_BINDING_KEY || DEFAULT_BINDING_KEY;
  await channel.assertQueue(queue, { durable: true });
  await channel.bindQueue(queue, process.env.RABBITMQ_EXCHANGE || DEFAULT_EXCHANGE, bindingKey);
}

export async function startRabbitConsumer(): Promise<void> {
  if (!channel || consumerStarted) {
    return;
  }

  const queue = process.env.RABBITMQ_QUEUE || DEFAULT_QUEUE;
  await channel.prefetch(10);
  await channel.consume(queue, (msg) => {
    if (!msg) return;

    try {
      const payloadText = msg.content.toString("utf8");
      const payload = JSON.parse(payloadText) as Record<string, unknown>;
      void MessageEventModel.create({
        queue,
        routingKey: msg.fields.routingKey,
        exchange: msg.fields.exchange,
        payload,
        status: "processed",
      });
      // eslint-disable-next-line no-console
      console.log(
        `[RabbitMQ] consumed ${msg.fields.routingKey}: ${JSON.stringify(payload)}`,
      );
      channel?.ack(msg);
    } catch (error) {
      void MessageEventModel.create({
        queue,
        routingKey: msg.fields.routingKey,
        exchange: msg.fields.exchange,
        payload: {
          raw: msg.content.toString("utf8"),
        },
        status: "invalid",
        error: error instanceof Error ? error.message : "invalid_json",
      });
      // eslint-disable-next-line no-console
      console.error("[RabbitMQ] invalid message, discarding:", error);
      channel?.nack(msg, false, false);
    }
  });

  consumerStarted = true;
}

export async function publishEvent(
  routingKey: string,
  payload: Record<string, unknown>,
): Promise<void> {
  if (!channel) {
    return;
  }

  const exchange = process.env.RABBITMQ_EXCHANGE || DEFAULT_EXCHANGE;
  const body = Buffer.from(
    JSON.stringify({
      ...payload,
      emittedAt: new Date().toISOString(),
    }),
  );

  channel.publish(exchange, routingKey, body, {
    contentType: "application/json",
    persistent: true,
  });
}

export async function closeRabbitMQ(): Promise<void> {
  if (channel) {
    await channel.close();
    channel = null;
    consumerStarted = false;
  }
  if (connection) {
    await connection.close();
    connection = null;
  }
}
