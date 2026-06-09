import mongoose, { Schema } from "mongoose";

export interface MessageEventDocument extends mongoose.Document {
  queue: string;
  routingKey: string;
  exchange: string;
  payload: Record<string, unknown>;
  status: "processed" | "invalid";
  error?: string;
  consumedAt: Date;
}

const messageEventSchema = new Schema<MessageEventDocument>({
  queue: { type: String, required: true },
  routingKey: { type: String, required: true },
  exchange: { type: String, required: true },
  payload: { type: Schema.Types.Mixed, required: true },
  status: {
    type: String,
    enum: ["processed", "invalid"],
    required: true,
  },
  error: { type: String },
  consumedAt: { type: Date, default: Date.now },
});

export const MessageEventModel = mongoose.model<MessageEventDocument>(
  "MessageEvent",
  messageEventSchema,
);
