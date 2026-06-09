import { Router } from "express";

import { DiseaseModel } from "./disease.model";
import { publishEvent } from "../../infrastructure/messaging/rabbitmq";
import { diagnoseFromSpreadsheetWithExclusions } from "./spreadsheet-diagnosis";
import { AnalysisHistoryModel } from "./analysis-history.model";
import { MessageEventModel } from "./message-event.model";
import { authMiddleware } from "../auth/auth.middleware";
import type { AuthRequest } from "../auth/auth.types";

const router = Router();
type Suggestion = {
  id: string;
  name: string;
  symptoms: string[];
  probability: number;
  score: number;
};

const symptomQuestionMap: Record<
  string,
  {
    question: string;
    description: string;
  }
> = {
  fever: {
    question: "O animal está com febre ou temperatura corporal elevada?",
    description: "Inclui febre, aumento de temperatura, prostração associada a febre.",
  },
  weight_loss: {
    question: "O animal apresentou perda de peso recente ou apetite reduzido?",
    description: "Emagrecimento, perda de condição corporal, menor consumo de alimento.",
  },
  nasal_discharge: {
    question: "Há secreção nasal, tosse ou dificuldade respiratória?",
    description: "Coriza, tosse, dispneia ou outros sinais respiratórios.",
  },
  diarrhea: {
    question: "O animal apresenta diarreia ou alterações importantes nas fezes?",
    description: "Fezes aquosas, com sangue ou muco, aumento da frequência de defecação.",
  },
};

router.get("/questions", async (_req, res) => {
  try {
    const diseases = await DiseaseModel.find({}).select({ symptoms: 1 }).lean().exec();

    const keys = new Set<string>();
    for (const d of diseases) {
      const symptoms = Array.isArray(d.symptoms) ? d.symptoms : [];
      for (const s of symptoms) {
        if (symptomQuestionMap[s]) keys.add(s);
      }
    }

    const selectedKeys = keys.size > 0 ? Array.from(keys) : Object.keys(symptomQuestionMap);
    const questions = selectedKeys.map((key) => ({
      key,
      question: symptomQuestionMap[key]!.question,
      description: symptomQuestionMap[key]!.description,
    }));

    await publishEvent("analytics.questions.requested", {
      totalQuestions: questions.length,
    });

    return res.json({ questions });
  } catch (error) {
    // eslint-disable-next-line no-console
    console.error("Error in GET /analytics/questions:", error);
    return res.status(500).json({ message: "Internal server error" });
  }
});

router.post("/diagnose", async (req, res) => {
  try {
    const { symptoms, excludedSymptoms } = req.body as {
      symptoms?: string[];
      excludedSymptoms?: string[];
    };

    if (!Array.isArray(symptoms) || symptoms.length === 0) {
      return res.status(400).json({ message: "symptoms array is required" });
    }

    const normalizedExcluded = Array.isArray(excludedSymptoms) ? excludedSymptoms : [];
    const suggestions: Suggestion[] = diagnoseFromSpreadsheetWithExclusions(
      symptoms,
      normalizedExcluded,
    );

    await publishEvent("analytics.diagnosis.completed", {
      symptoms,
      suggestionsCount: suggestions.length,
      topSuggestion: suggestions[0]?.name ?? null,
    });

    return res.json({
      symptoms,
      suggestions,
    });
  } catch (error) {
    // eslint-disable-next-line no-console
    console.error("Error in POST /analytics/diagnose:", error);
    return res.status(500).json({ message: "Internal server error" });
  }
});

router.use("/history", authMiddleware);

router.post("/history", async (req, res) => {
  try {
    const authReq = req as AuthRequest;
    const userId = authReq.user?.sub;
    if (!userId) {
      return res.status(401).json({ message: "Unauthorized" });
    }

    const {
      initialInput,
      selectedSymptoms,
      excludedSymptoms,
      suggestions,
      finalDiagnosis,
      chatMessages,
    } = req.body as {
      initialInput?: string;
      selectedSymptoms?: string[];
      excludedSymptoms?: string[];
      suggestions?: Suggestion[];
      finalDiagnosis?: string;
      chatMessages?: { tipo: "usuario" | "ia"; texto: string; hora: string }[];
    };

    if (!initialInput || !Array.isArray(suggestions) || !Array.isArray(chatMessages)) {
      return res.status(400).json({ message: "invalid payload for analysis history" });
    }

    const history = await AnalysisHistoryModel.create({
      userId,
      initialInput,
      selectedSymptoms: Array.isArray(selectedSymptoms) ? selectedSymptoms : [],
      excludedSymptoms: Array.isArray(excludedSymptoms) ? excludedSymptoms : [],
      suggestions,
      finalDiagnosis,
      chatMessages: chatMessages.map((m) => ({
        ...m,
        hora: new Date(m.hora),
      })),
    });

    return res.status(201).json({ id: history.id });
  } catch (error) {
    // eslint-disable-next-line no-console
    console.error("Error in POST /analytics/history:", error);
    return res.status(500).json({ message: "Internal server error" });
  }
});

router.get("/history", async (_req, res) => {
  try {
    const authReq = _req as AuthRequest;
    const userId = authReq.user?.sub;
    if (!userId) {
      return res.status(401).json({ message: "Unauthorized" });
    }

    const rows = await AnalysisHistoryModel.find({ userId })
      .sort({ createdAt: -1 })
      .limit(30)
      .lean()
      .exec();

    return res.json({
      data: rows.map((row) => ({
        id: String(row._id),
        initialInput: row.initialInput,
        selectedSymptoms: row.selectedSymptoms,
        excludedSymptoms: row.excludedSymptoms,
        suggestions: row.suggestions,
        finalDiagnosis: row.finalDiagnosis,
        chatMessages: row.chatMessages,
        createdAt: row.createdAt,
      })),
    });
  } catch (error) {
    // eslint-disable-next-line no-console
    console.error("Error in GET /analytics/history:", error);
    return res.status(500).json({ message: "Internal server error" });
  }
});

router.get("/message-events", async (req, res) => {
  try {
    const page = Math.max(1, Number(req.query.page ?? 1));
    const limit = Math.min(100, Math.max(1, Number(req.query.limit ?? 20)));
    const skip = (page - 1) * limit;

    const [items, total] = await Promise.all([
      MessageEventModel.find({})
        .sort({ consumedAt: -1 })
        .skip(skip)
        .limit(limit)
        .lean()
        .exec(),
      MessageEventModel.countDocuments({}),
    ]);

    return res.json({
      data: items.map((item) => ({
        id: String(item._id),
        queue: item.queue,
        routingKey: item.routingKey,
        exchange: item.exchange,
        payload: item.payload,
        status: item.status,
        error: item.error,
        consumedAt: item.consumedAt,
      })),
      pagination: {
        page,
        limit,
        total,
        totalPages: Math.ceil(total / limit),
      },
    });
  } catch (error) {
    // eslint-disable-next-line no-console
    console.error("Error in GET /analytics/message-events:", error);
    return res.status(500).json({ message: "Internal server error" });
  }
});

export default router;

