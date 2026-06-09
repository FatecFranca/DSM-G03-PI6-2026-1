import mongoose, { Schema } from "mongoose";

type DiagnosisSuggestion = {
  id: string;
  name: string;
  symptoms: string[];
  probability: number;
  score: number;
};

type ChatMessage = {
  tipo: "usuario" | "ia";
  texto: string;
  hora: Date;
};

export interface AnalysisHistoryDocument extends mongoose.Document {
  userId: string;
  initialInput: string;
  selectedSymptoms: string[];
  excludedSymptoms: string[];
  suggestions: DiagnosisSuggestion[];
  finalDiagnosis?: string;
  chatMessages: ChatMessage[];
  createdAt: Date;
}

const suggestionSchema = new Schema<DiagnosisSuggestion>(
  {
    id: { type: String, required: true },
    name: { type: String, required: true },
    symptoms: { type: [String], required: true, default: [] },
    probability: { type: Number, required: true },
    score: { type: Number, required: true },
  },
  { _id: false },
);

const messageSchema = new Schema<ChatMessage>(
  {
    tipo: {
      type: String,
      enum: ["usuario", "ia"],
      required: true,
    },
    texto: { type: String, required: true },
    hora: { type: Date, required: true },
  },
  { _id: false },
);

const analysisHistorySchema = new Schema<AnalysisHistoryDocument>({
  userId: { type: String, required: true, index: true },
  initialInput: { type: String, required: true },
  selectedSymptoms: { type: [String], required: true, default: [] },
  excludedSymptoms: { type: [String], required: true, default: [] },
  suggestions: { type: [suggestionSchema], required: true, default: [] },
  finalDiagnosis: { type: String },
  chatMessages: { type: [messageSchema], required: true, default: [] },
  createdAt: { type: Date, default: Date.now },
});

export const AnalysisHistoryModel = mongoose.model<AnalysisHistoryDocument>(
  "AnalysisHistory",
  analysisHistorySchema,
);
