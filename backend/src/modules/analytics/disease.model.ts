import mongoose, { Schema } from "mongoose";

export interface DiseaseDocument extends mongoose.Document {
  name: string;
  species: string;
  symptoms: string[]; // chaves normalizadas usadas pelo motor de diagnóstico
  rawSymptomsText: string; // texto completo de sintomas vindo do dataset
}

const diseaseSchema = new Schema<DiseaseDocument>({
  name: {
    type: String,
    required: true,
  },
  species: {
    type: String,
    required: true,
    default: "cattle",
  },
  symptoms: {
    type: [String],
    required: true,
    default: [],
  },
  rawSymptomsText: {
    type: String,
    required: true,
  },
});

export const DiseaseModel = mongoose.model<DiseaseDocument>("Disease", diseaseSchema);

