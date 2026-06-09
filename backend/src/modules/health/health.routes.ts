import { Router } from "express";

import { authMiddleware } from "../auth/auth.middleware";
import { AnimalModel } from "../animals/animal.model";
import { HealthRecordModel } from "./health.model";

const router = Router();

router.use(authMiddleware);

router.get("/", async (_req, res) => {
  try {
    const records = await HealthRecordModel.find({})
      .populate("animalId", "identifier name")
      .sort({ date: -1 })
      .lean()
      .exec();

    return res.json({
      data: records.map((record) => ({
        id: String(record._id),
        animalId: typeof record.animalId === "object" ? String(record.animalId._id) : String(record.animalId),
        animalIdentifier:
          typeof record.animalId === "object" && "identifier" in record.animalId
            ? record.animalId.identifier
            : undefined,
        animalName:
          typeof record.animalId === "object" && "name" in record.animalId ? record.animalId.name : undefined,
        type: record.type,
        description: record.description,
        date: record.date,
        title: record.title,
        symptoms: record.symptoms,
        medication: record.medication,
        dosage: record.dosage,
        treatment: record.treatment,
        veterinarian: record.veterinarian,
        registeredBy: record.registeredBy,
        nextDate: record.nextDate,
        endDate: record.endDate,
        status: record.status,
        deathCause: record.deathCause,
        createdAt: record.createdAt,
      })),
    });
  } catch (error) {
    // eslint-disable-next-line no-console
    console.error("Error in GET /health-records:", error);
    return res.status(500).json({ message: "Internal server error" });
  }
});

router.post("/", async (req, res) => {
  try {
    const {  animalIdentifier, type, description, date, title, symptoms,
        medication, dosage, treatment, veterinarian, registeredBy,
        nextDate, endDate, status, deathCause } = req.body as {
      animalIdentifier?: string;
      type?: string;
      description?: string;
      date?: string;
      title?: string;
      symptoms?: string[];
      medication?: string;
      dosage?: string;
      treatment?: string;
      veterinarian?: string;
      registeredBy?: string;
      nextDate?: string;
      endDate?: string;
      status?: string;
      deathCause?: string;
    };

    if (!animalIdentifier || !type || !description || !date) {
      return res.status(400).json({ message: "animalIdentifier, type, description and date are required" });
    }

    const animal = await AnimalModel.findOne({ identifier: animalIdentifier }).exec();
    if (!animal) {
      return res.status(404).json({ message: "Animal not found for provided identifier" });
    }

    const record = await HealthRecordModel.create({
      animalId: animal._id,
      type,
      description,
      date: new Date(date),
      title,
      symptoms,
      medication,
      dosage,
      treatment,
      veterinarian,
      registeredBy,
      nextDate: nextDate ? new Date(nextDate) : undefined,
      endDate: endDate ? new Date(endDate) : undefined,
      status,
      deathCause,
    });

    // Atualizar o status de saúde do animal baseado no tipo de registro
    let healthStatus = animal.healthStatus || 'saudável';
    
    if (type === 'Óbito' || status === 'death') {
      healthStatus = 'óbito';
    } else if (type === 'Doença' || status === 'active') {
      healthStatus = 'doente';
    } else if (type === 'Tratamento' || status === 'treatment') {
      healthStatus = 'em tratamento';
    } else if (type === 'Checkup' || type === 'Vacina') {
      // Para checkup e vacina, manter o status atual ou marcar como observação
      if (healthStatus === 'saudável') {
        healthStatus = 'saudável';
      }
    }
    
    // Atualizar o animal com o novo status
    await AnimalModel.findByIdAndUpdate(
      animal._id,
      { healthStatus, lastCheckup: new Date(date) },
      { new: true }
    ).exec();

    return res.status(201).json(record);
  } catch (error) {
    // eslint-disable-next-line no-console
    console.error("Error in POST /health:", error);
    return res.status(500).json({ message: "Internal server error" });
  }
});

router.put("/:id", async (req, res) => {
  try {
    const { id } = req.params;
    const { type, description, date, title, symptoms, medication, dosage, treatment, veterinarian, registeredBy, nextDate, endDate, status, deathCause } = req.body as {
      type?: string;
      description?: string;
      date?: string;
      title?: string;
      symptoms?: string[];
      medication?: string;
      dosage?: string;
      treatment?: string;
      veterinarian?: string;
      registeredBy?: string;
      nextDate?: string;
      endDate?: string;
      status?: string;
      deathCause?: string;
    };

    const updated = await HealthRecordModel.findByIdAndUpdate(
      id,
      {
        ...(type ? { type } : {}),
        ...(description ? { description } : {}),
        ...(date ? { date: new Date(date) } : {}),
        ...(title ? { title } : {}),
        ...(symptoms ? { symptoms } : {}),
        ...(medication ? { medication } : {}),
        ...(dosage ? { dosage } : {}),
        ...(treatment ? { treatment } : {}),
        ...(veterinarian ? { veterinarian } : {}),
        ...(registeredBy ? { registeredBy } : {}),
        ...(nextDate ? { nextDate: new Date(nextDate) } : {}),
        ...(endDate ? { endDate: new Date(endDate) } : {}),
        ...(status ? { status } : {}),
        ...(deathCause ? { deathCause } : {}),
      },
      { new: true },
    ).exec();

    if (!updated) {
      return res.status(404).json({ message: "Health record not found" });
    }

    return res.json(updated);
  } catch (error) {
    // eslint-disable-next-line no-console
    console.error("Error in PUT /health-records/:id:", error);
    return res.status(500).json({ message: "Internal server error" });
  }
});

router.get("/animal/:identifier", async (req, res) => {
  const { identifier } = req.params;

  const animal = await AnimalModel.findOne({ identifier }).exec();
  if (!animal) {
    return res.status(404).json({ message: "Animal not found for provided identifier" });
  }

  const records = await HealthRecordModel.find({ animalId: animal._id })
    .sort({ date: -1 })
    .exec();

  return res.json(records);
});

export default router;

