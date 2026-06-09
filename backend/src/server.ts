import dotenv from "dotenv";
import app from "./app";
import { connectDatabase } from "./config/database";
import { closeRabbitMQ, initRabbitMQ, startRabbitConsumer } from "./infrastructure/messaging/rabbitmq";

dotenv.config();

const PORT = process.env.PORT || 3000;

async function bootstrap() {
  try {
    await connectDatabase();
    await initRabbitMQ();
    await startRabbitConsumer();
    // eslint-disable-next-line no-console
    console.log("Connected to MongoDB");
    // eslint-disable-next-line no-console
    console.log("RabbitMQ integration ready");
    // eslint-disable-next-line no-console
    console.log("RabbitMQ consumer started");

    app.listen(PORT, () => {
      // eslint-disable-next-line no-console
      console.log(`Agrotech backend listening on port ${PORT}`);
      // eslint-disable-next-line no-console
      console.log(`Swagger UI: http://localhost:${PORT}/docs`);
      // eslint-disable-next-line no-console
      console.log(`Swagger JSON: http://localhost:${PORT}/docs/openapi.json`);
    });
  } catch (error) {
    // eslint-disable-next-line no-console
    console.error("Failed to start server:", error);
    process.exit(1);
  }
}

process.on("SIGINT", async () => {
  await closeRabbitMQ();
  process.exit(0);
});

process.on("SIGTERM", async () => {
  await closeRabbitMQ();
  process.exit(0);
});

void bootstrap();

