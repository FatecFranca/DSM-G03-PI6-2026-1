import fs from "fs";
import path from "path";

type SpreadsheetRow = {
  Doenca: string;
  Sintomas: string;
};

function resolveDataFile(): string {
  return path.resolve(
    process.cwd(),
    process.env.DIAGNOSIS_SPREADSHEET || "../mining-service/doencas4.csv",
  );
}

function resolveMaxDiseases(): number {
  return Number(process.env.DIAGNOSIS_MAX_DISEASES || "5");
}
const DEFAULT_DISEASE_SET = [
  "Febre_Aftosa",
  "Doenca_Pele_Nodular",
  "Miiase",
  "Acidose",
  "Coccidiose",
];

const symptomAliases: Record<string, string[]> = {
  fever: ["febre", "fever", "temperatura", "pyrexia"],
  diarrhea: ["diarreia", "diarrhea", "diarrhoea", "fezes", "caganeira"],
  nasal_discharge: ["tosse", "cough", "respira", "respir", "nasal", "coriza", "dispne"],
  weight_loss: ["perda de peso", "weight loss", "emagrec", "apetite", "anorexia"],
};

let cache: SpreadsheetRow[] | null = null;

function readRows(): SpreadsheetRow[] {
  if (cache) return cache;

  const content = fs.readFileSync(resolveDataFile(), "utf8");
  const lines = content
    .split(/\r?\n/)
    .map((line) => line.trim())
    .filter(Boolean);

  if (lines.length <= 1) {
    cache = [];
    return cache;
  }

  const headers = lines[0].split(";");
  const idxDoenca = headers.findIndex((h) => h.toLowerCase().includes("doenca"));
  const idxSintomas = headers.findIndex((h) => h.toLowerCase().includes("sintoma"));

  const rows: SpreadsheetRow[] = [];
  for (const line of lines.slice(1)) {
    const cols = line.split(";");
    rows.push({
      Doenca: (cols[idxDoenca] ?? "").trim(),
      Sintomas: (cols[idxSintomas] ?? "").trim().toLowerCase(),
    });
  }

  cache = rows;
  return rows;
}

export function diagnoseFromSpreadsheet(symptoms: string[]) {
  return diagnoseFromSpreadsheetWithExclusions(symptoms, []);
}

export function diagnoseFromSpreadsheetWithExclusions(
  symptoms: string[],
  excludedSymptoms: string[],
) {
  const allRows = readRows();
  const chosenRows = allRows.filter((r) => DEFAULT_DISEASE_SET.includes(r.Doenca));
  const rows = (chosenRows.length > 0 ? chosenRows : allRows).slice(0, resolveMaxDiseases());
  if (rows.length === 0) return [];

  const candidates = rows
    .map((row, index) => {
      const matchedSymptoms: string[] = [];
      const presentSymptoms = new Set<string>();

      for (const symptom of Object.keys(symptomAliases)) {
        const aliases = symptomAliases[symptom] ?? [symptom];
        const hasAlias = aliases.some((alias) => row.Sintomas.includes(alias));
        if (hasAlias) {
          presentSymptoms.add(symptom);
        }
      }

      for (const s of symptoms) {
        if (presentSymptoms.has(s)) matchedSymptoms.push(s);
      }

      const hasExcluded = excludedSymptoms.some((s) => presentSymptoms.has(s));
      if (hasExcluded) {
        return null;
      }

      const score = matchedSymptoms.length;
      const probability = score / Math.max(symptoms.length, 1);

      return {
        id: `sheet-${index + 1}`,
        name: row.Doenca || "Doenca nao identificada",
        symptoms: matchedSymptoms,
        probability,
        score,
      };
    })
    .filter((item): item is NonNullable<typeof item> => item !== null && item.score > 0)
    .sort((a, b) => b.probability - a.probability)
    .slice(0, 5);

  return candidates;
}
