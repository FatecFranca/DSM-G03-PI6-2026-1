import mongoose, { Schema } from "mongoose";

export interface HealthRecordDocument extends mongoose.Document {
  animalId: mongoose.Types.ObjectId;
  type: "Doença" | "Tratamento" | "Vacina" | "Checkup" | "Óbito" | "Praga" | "Outro";
  description: string;
  date: Date;
  createdAt: Date;
  title?: string;
  status?: string;
  symptoms?: string[];
  medication?: string;
  dosage?: string;
  treatment?: string;
  veterinarian?: string;
  registeredBy?: string;
  nextDate?: Date;
  endDate?: Date;
  deathCause?: string;
}

const healthRecordSchema = new Schema<HealthRecordDocument>({
  animalId: { type: Schema.Types.ObjectId, ref: "Animal", required: true },
  type: {
    type: String,
    enum: ["Doença", "Tratamento", "Vacina", "Checkup", "Óbito", "Praga", "Outro"],
    required: true,
  },
  title: { type: String },
  description: { type: String, required: true },
  date: { type: Date, required: true },
  status: { type: String, default: "active" },
  symptoms: [{ type: String }],
  medication: { type: String },
  dosage: { type: String },
  treatment: { type: String },
  veterinarian: { type: String },
  registeredBy: { type: String },
  nextDate: { type: Date },
  endDate: { type: Date },
  deathCause: { type: String },
  createdAt: { type: Date, default: Date.now },
});

export const HealthRecordModel = mongoose.model<HealthRecordDocument>(
  "HealthRecord",
  healthRecordSchema,
);

