import { Router } from "express";
import mongoose from "mongoose";
import type { AuthRequest } from "../auth/auth.types";
import { authMiddleware } from "../auth/auth.middleware";
import { AnimalModel } from "./animal.model";

const router = Router();
router.use(authMiddleware);

const UPDATABLE_FIELDS = [
  'name', 'species', 'breed', 'farm', 'lot', 'gender',
  'purchaseStatus', 'healthStatus', 'weight', 'temperature',
  'production', 'color', 'mother', 'father', 'birthWeight',
  'notes', 'status',
] as const;

router.get("/", async (_req, res) => {
  const animals = await AnimalModel.find().sort({ createdAt: -1 }).exec();
  return res.json({ data: animals });
});

router.post("/", async (req: AuthRequest, res) => {
  try {
    const { identifier, ...rest } = req.body;

    if (!identifier) {
      return res.status(400).json({ message: "identifier is required" });
    }

    const exists = await AnimalModel.findOne({ identifier }).exec();
    if (exists) {
      return res.status(409).json({ message: "Animal already exists with this identifier" });
    }

    const data: Record<string, unknown> = { identifier };
    for (const field of UPDATABLE_FIELDS) {
      if (rest[field] !== undefined && rest[field] !== null) {
        data[field] = rest[field];
      }
    }
    if (rest.birthDate) data.birthDate = new Date(rest.birthDate);
    if (rest.acquisitionDate) data.acquisitionDate = new Date(rest.acquisitionDate);

    const animal = await AnimalModel.create(data);
    return res.status(201).json(animal);
  } catch (error) {
    console.error("Error in POST /animals:", error);
    return res.status(500).json({ message: "Internal server error" });
  }
});

router.get("/:id", async (req, res) => {
  try {
    const { id } = req.params;
    if (!mongoose.Types.ObjectId.isValid(id)) {
      return res.status(400).json({ message: "Invalid animal id" });
    }
    const animal = await AnimalModel.findById(id).exec();
    if (!animal) return res.status(404).json({ message: "Animal not found" });
    return res.json(animal);
  } catch (error) {
    console.error("Error in GET /animals/:id:", error);
    return res.status(500).json({ message: "Internal server error" });
  }
});

router.put("/:id", async (req, res) => {
  try {
    const { id } = req.params;
    if (!mongoose.Types.ObjectId.isValid(id)) {
      return res.status(400).json({ message: "Invalid animal id" });
    }

    const animal = await AnimalModel.findById(id).exec();
    if (!animal) return res.status(404).json({ message: "Animal not found" });

    // Atualiza todos os campos enviados
    for (const field of UPDATABLE_FIELDS) {
      if (req.body[field] !== undefined) {
        (animal as any)[field] = req.body[field];
      }
    }
    if (req.body.birthDate !== undefined) {
      animal.birthDate = req.body.birthDate ? new Date(req.body.birthDate) : undefined;
    }
    if (req.body.acquisitionDate !== undefined) {
      animal.acquisitionDate = req.body.acquisitionDate ? new Date(req.body.acquisitionDate) : undefined;
    }

    console.log('PUT /animals/:id — salvando:', JSON.stringify(req.body, null, 2));

    const updated = await animal.save();
    return res.json(updated);
  } catch (error) {
    console.error("Error in PUT /animals/:id:", error);
    return res.status(500).json({ message: "Internal server error" });
  }
});

export default router;