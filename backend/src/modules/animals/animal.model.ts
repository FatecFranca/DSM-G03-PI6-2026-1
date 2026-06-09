import mongoose, { Schema } from "mongoose";

export interface AnimalDocument extends mongoose.Document {
  identifier: string;
  name?: string;
  species?: string;
  breed?: string;
  farm?: string;
  lot?: string;
  gender?: string;
  purchaseStatus?: string;
  healthStatus?: string;
  status?: string;
  weight?: number;
  temperature?: number;
  production?: number;
  color?: string;
  mother?: string;
  father?: string;
  birthWeight?: number;
  birthDate?: Date;
  acquisitionDate?: Date;
  notes?: string;
  createdAt: Date;
  lastCheckup?: Date;
}

const animalSchema = new Schema<AnimalDocument>(
  {
    identifier: {
      type: String,
      required: true,
      unique: true,
      trim: true,
    },
    name: {
      type: String,
    },
    species: {
      type: String,
      enum: ['Bovino', 'Suíno', 'Equino', 'Ovino', 'Caprino', 'Ave', 'Outros'],
    },
    breed: {
      type: String,
    },
    farm: {
      type: String,
    },
    lot: {
      type: String,
      trim: true,
    },
    gender: {
      type: String,
      enum: ['Macho', 'Fêmea', 'Castrado'],
      trim: true,
    },
    purchaseStatus: {
      type: String,
      trim: true,
    },
    healthStatus: {
      type: String,
      trim: true,
    },
    status: {
      type: String,
      enum: ['healthy', 'sick', 'treatment', 'observation'],
      default: 'healthy',
    },
    weight: {
      type: Number,
      min: 0,
    },
    temperature: {
      type: Number,
      min: 0,
      max: 50,
    },
    production: {
      type: Number,
      min: 0,
    },
    color: {
      type: String,
      trim: true,
    },
    mother: {
      type: String,
      trim: true,
    },
    father: {
      type: String,
      trim: true,
    },
    birthWeight: {
      type: Number,
    },
    birthDate: {
      type: Date,
    },
    acquisitionDate: {
      type: Date,
    },
    notes: {
      type: String,
      trim: true,
    },
    createdAt: {
      type: Date,
      default: Date.now,
    },
    lastCheckup: {
      type: Date,
      default: Date.now,
    },
  },
  {
    timestamps: true, // Adiciona createdAt e updatedAt automaticamente
  }
);

// Índices
animalSchema.index({ identifier: 1 });
animalSchema.index({ species: 1 });
animalSchema.index({ farm: 1 });
animalSchema.index({ status: 1 });

export const AnimalModel = mongoose.model<AnimalDocument>("Animal", animalSchema);