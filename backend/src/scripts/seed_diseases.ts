import dotenv from "dotenv";

import { connectDatabase } from "../config/database";
import { DiseaseModel } from "../modules/analytics/disease.model";

dotenv.config();

const DATASET_URL =
  "https://datasets-server.huggingface.co/rows?dataset=Dharine%2Flivestock_411&config=default&split=train&offset=0&length=100";

function extractTags(symptomsText: string): string[] {
  const lower = symptomsText.toLowerCase();
  const tags: string[] = [];

  if (lower.includes("fever") || lower.includes("pyrexia")) {
    tags.push("fever");
  }
  if (lower.includes("weight loss") || lower.includes("emaciation") || lower.includes("reduced weight")) {
    tags.push("weight_loss");
  }
  if (
    lower.includes("nasal discharge") ||
    lower.includes("cough") ||
    lower.includes("dyspnea") ||
    lower.includes("respiratory")
  ) {
    tags.push("nasal_discharge");
  }
  if (lower.includes("diarrhea") || lower.includes("diarrhoea")) {
    tags.push("diarrhea");
  }

  return Array.from(new Set(tags));
}

async function fetchDataset() {
  const response = await fetch(DATASET_URL);
  if (!response.ok) {
    const text = await response.text();
    throw new Error(
      `Failed to fetch dataset: ${response.status} ${response.statusText} - ${text}`,
    );
  }

  const json = (await response.json()) as {
    rows: { row: Record<string, unknown> }[];
  };

  return json.rows.map((entry) => entry.row);
}

async function seedDiseases() {
  await connectDatabase();

  const rows = await fetchDataset();

  const bulk: { name: string; species: string; symptoms: string[]; rawSymptomsText: string }[] = [];

  for (const row of rows) {
    const name =
      (row["Disease Name"] as string | undefined) ??
      (row["Disease"] as string | undefined) ??
      (row["disease"] as string | undefined);

    const species = (row["Species"] as string | undefined) ?? "cattle";
    const symptomsText =
      (row["Symptoms"] as string | undefined) ??
      (row["symptoms"] as string | undefined) ??
      (row["Signs"] as string | undefined) ??
      "";

    if (!name || !symptomsText) continue;

    const tags = extractTags(symptomsText);

    bulk.push({
      name,
      species,
      symptoms: tags,
      rawSymptomsText: symptomsText,
    });
  }

  await DiseaseModel.deleteMany({});
  if (bulk.length > 0) {
    await DiseaseModel.insertMany(bulk);
  }

  // eslint-disable-next-line no-console
  console.log(`Seeded ${bulk.length} diseases from dataset`);
}

seedDiseases()
  .then(() => {
    process.exit(0);
  })
  .catch((error) => {
    // eslint-disable-next-line no-console
    console.error("Error seeding diseases:", error);
    process.exit(1);
  });

