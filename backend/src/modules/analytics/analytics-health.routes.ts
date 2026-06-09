// backend/routes/analytics-health.routes.ts
import { Router } from "express";
import { authMiddleware } from "../auth/auth.middleware";
import { HealthRecordModel } from "../health/health.model";
import { AnimalModel } from "../animals/animal.model";
import type { AuthRequest } from "../auth/auth.types";

const router = Router();
router.use(authMiddleware);

// GET /analytics/summary - Resumo geral
router.get("/summary", async (req: AuthRequest, res) => {
  try {
    // Total de casos (registros de doença)
    const totalCases = await HealthRecordModel.countDocuments({
      type: { $in: ["Doença", "Doenca", "Praga"] }
    });

    // Total de tratamentos
    const totalTreatments = await HealthRecordModel.countDocuments({
      type: { $in: ["Tratamento", "treatment"] }
    });

    // Tratamentos concluídos com sucesso (status completed/recovered)
    const recovered = await HealthRecordModel.countDocuments({
      status: { $in: ["recovered", "completed", "curado"] }
    });
    
    const successRate = totalTreatments > 0 ? (recovered / totalTreatments) * 100 : 0;

    // Animais monitorados (excluindo óbitos)
    const monitoredAnimals = await AnimalModel.countDocuments({
      healthStatus: { $ne: "óbito" }
    });

    // Insights baseados em dados reais
    const topDisease = await HealthRecordModel.aggregate([
      { $match: { type: { $in: ["Doença", "Doenca", "Praga"] } } },
      { $group: { _id: "$description", count: { $sum: 1 } } },
      { $sort: { count: -1 } },
      { $limit: 1 }
    ]);

    const topDiseaseName = topDisease[0]?._id || "doenças";
    const topDiseaseCount = topDisease[0]?.count || 0;

    // Doenças respiratórias no inverno
    const winterMonths = [6, 7, 8]; // Junho, Julho, Agosto
    const respiratoryInWinter = await HealthRecordModel.countDocuments({
      type: { $in: ["Doença", "Doenca"] },
      description: { $regex: /respirató|pneumonia|tosse|respira/i },
      $expr: { $in: [{ $month: "$date" }, winterMonths] }
    });

    return res.json({
      totalCases,
      totalTreatments,
      successRate: Math.round(successRate),
      monitoredAnimals,
      mainInsight: topDiseaseCount > 0 
        ? `${topDiseaseName} é a ocorrência mais frequente`
        : "Nenhuma doença registrada ainda",
      mainInsightDetail: topDiseaseCount > 0
        ? `${topDiseaseCount} ${topDiseaseCount === 1 ? 'caso' : 'casos'} registrado${topDiseaseCount === 1 ? '' : 's'}`
        : "Registre doenças para gerar análises",
      secondaryInsight: "Taxa de sucesso dos tratamentos",
      secondaryInsightDetail: `${Math.round(successRate)}% dos tratamentos foram concluídos com sucesso`,
      tertiaryInsight: respiratoryInWinter > 0 
        ? "Doenças respiratórias no inverno"
        : "Aguardando mais dados",
      tertiaryInsightDetail: respiratoryInWinter > 0
        ? `${respiratoryInWinter} caso${respiratoryInWinter === 1 ? '' : 's'} registrado${respiratoryInWinter === 1 ? '' : 's'} durante o inverno`
        : "Registre ocorrências para análise sazonal",
    });
  } catch (error) {
    console.error("Error in GET /analytics/summary:", error);
    return res.status(500).json({ message: "Internal server error" });
  }
});

// GET /analytics/monthly - Ocorrências mensais
router.get("/monthly", async (req: AuthRequest, res) => {
  try {
    const months = ["Jan", "Fev", "Mar", "Abr", "Mai", "Jun", "Jul", "Ago", "Set", "Out", "Nov", "Dez"];
    const currentYear = new Date().getFullYear();
    
    const monthlyData = await Promise.all(months.map(async (month, index) => {
      const startDate = new Date(currentYear, index, 1);
      const endDate = new Date(currentYear, index + 1, 0);
      
      // Doenças específicas
      const mastite = await HealthRecordModel.countDocuments({
        type: { $in: ["Doença", "Doenca"] },
        description: { $regex: /mastite|mamite|úbere/i },
        date: { $gte: startDate, $lte: endDate }
      });
      
      const pneumonia = await HealthRecordModel.countDocuments({
        type: { $in: ["Doença", "Doenca"] },
        description: { $regex: /pneumonia|respiratória|tosse/i },
        date: { $gte: startDate, $lte: endDate }
      });
      
      const diarreia = await HealthRecordModel.countDocuments({
        type: { $in: ["Doença", "Doenca"] },
        description: { $regex: /diarreia|diarréia|fezes moles/i },
        date: { $gte: startDate, $lte: endDate }
      });
      
      const outros = await HealthRecordModel.countDocuments({
        type: { $in: ["Doença", "Doenca"] },
        date: { $gte: startDate, $lte: endDate },
        $nor: [
          { description: { $regex: /mastite|mamite|úbere/i } },
          { description: { $regex: /pneumonia|respiratória|tosse/i } },
          { description: { $regex: /diarreia|diarréia|fezes moles/i } }
        ]
      });
      
      return {
        month,
        total: mastite + pneumonia + diarreia + outros,
        diseases: { mastite, pneumonia, diarreia, outros }
      };
    }));
    
    return res.json({ data: monthlyData });
  } catch (error) {
    console.error("Error in GET /analytics/monthly:", error);
    return res.status(500).json({ message: "Internal server error" });
  }
});

// GET /analytics/diseases - Distribuição de doenças
router.get("/diseases", async (req: AuthRequest, res) => {
  try {
    const diseases = await HealthRecordModel.aggregate([
      { $match: { type: { $in: ["Doença", "Doenca", "Praga"] } } },
      { $group: { 
        _id: { $toLower: "$description" },
        count: { $sum: 1 },
        originalName: { $first: "$description" }
      } },
      { $sort: { count: -1 } },
      { $limit: 6 }
    ]);
    
    // Se não houver dados, retorna array vazio
    const data = diseases.map(d => ({ 
      name: d.originalName || d._id, 
      count: d.count 
    }));
    
    return res.json({ data });
  } catch (error) {
    console.error("Error in GET /analytics/diseases:", error);
    return res.json({ data: [] });
  }
});

// GET /analytics/recovery - Tempo médio de recuperação
router.get("/recovery", async (req: AuthRequest, res) => {
  try {
    // Buscar tratamentos que têm data de início e fim
    const treatments = await HealthRecordModel.find({
      type: { $in: ["Tratamento", "treatment"] },
      date: { $exists: true },
      endDate: { $exists: true, $ne: null }
    }).lean();

    // Calcular média por tipo de doença
    const recoveryMap = new Map<string, { total: number; count: number }>();
    
    for (const treatment of treatments) {
      const diseaseType = treatment.description?.toLowerCase() || "outros";
      const startDate = new Date(treatment.date);
      const endDate = new Date(treatment.endDate!);
      const days = Math.ceil((endDate.getTime() - startDate.getTime()) / (1000 * 60 * 60 * 24));
      
      if (days > 0 && days < 365) {
        let key = "outros";
        if (diseaseType.includes("mastite")) key = "Mastite";
        else if (diseaseType.includes("pneumonia")) key = "Pneumonia";
        else if (diseaseType.includes("diarreia")) key = "Diarreia";
        else if (diseaseType.includes("febre")) key = "Febre Aftosa";
        
        const current = recoveryMap.get(key) || { total: 0, count: 0 };
        recoveryMap.set(key, { total: current.total + days, count: current.count + 1 });
      }
    }

    // Se não houver dados suficientes, retorna dados padrão ou vazio
    const data = Array.from(recoveryMap.entries()).map(([disease, { total, count }]) => ({
      disease,
      days: Math.round(total / count)
    })).sort((a, b) => b.days - a.days);
    
    return res.json({ data });
  } catch (error) {
    console.error("Error in GET /analytics/recovery:", error);
    return res.json({ data: [] });
  }
});

// GET /analytics/seasonal - Padrões sazonais
router.get("/seasonal", async (req: AuthRequest, res) => {
  try {
    const seasons = [
      { name: "Verão", months: [12, 1, 2], insight: "Maior incidência de problemas de pele e parasitas" },
      { name: "Outono", months: [3, 4, 5], insight: "Casos moderados de doenças respiratórias" },
      { name: "Inverno", months: [6, 7, 8], insight: "Pico de doenças respiratórias" },
      { name: "Primavera", months: [9, 10, 11], insight: "Aumento de alergias e reprodução de parasitas" },
    ];
    
    const seasonalData = await Promise.all(seasons.map(async (season) => {
      const count = await HealthRecordModel.countDocuments({
        type: { $in: ["Doença", "Doenca", "Praga"] },
        $expr: {
          $in: [{ $month: "$date" }, season.months]
        }
      });
      
      return {
        season: season.name,
        count,
        insight: season.insight
      };
    }));
    
    return res.json({ data: seasonalData });
  } catch (error) {
    console.error("Error in GET /analytics/seasonal:", error);
    return res.json({ data: [] });
  }
});

// GET /analytics/most-affected - Animais mais afetados
router.get("/most-affected", async (req: AuthRequest, res) => {
  try {
    const affected = await HealthRecordModel.aggregate([
      { $match: { type: { $in: ["Doença", "Doenca", "Praga"] } } },
      { $group: { _id: "$animalId", diseaseCount: { $sum: 1 } } },
      { $sort: { diseaseCount: -1 } },
      { $limit: 5 },
      {
        $lookup: {
          from: "animals",
          localField: "_id",
          foreignField: "_id",
          as: "animal"
        }
      }
    ]);
    
    const data = affected.map(item => {
      const animal = item.animal?.[0] || {};
      return {
        id: item._id,
        name: animal.name || animal.identifier || "Animal",
        identifier: animal.identifier,
        diseaseCount: item.diseaseCount
      };
    });
    
    return res.json({ data });
  } catch (error) {
    console.error("Error in GET /analytics/most-affected:", error);
    return res.json({ data: [] });
  }
});

// GET /analytics/predictions - Alertas preditivos (baseados em dados)
router.get("/predictions", async (req: AuthRequest, res) => {
  try {
    const alerts = [];
    
    // Verificar aumento recente de casos
    const lastMonth = new Date();
    lastMonth.setMonth(lastMonth.getMonth() - 1);
    
    const previousMonth = new Date();
    previousMonth.setMonth(previousMonth.getMonth() - 2);
    
    const recentCases = await HealthRecordModel.countDocuments({
      type: { $in: ["Doença", "Doenca"] },
      date: { $gte: lastMonth }
    });
    
    const previousCases = await HealthRecordModel.countDocuments({
      type: { $in: ["Doença", "Doenca"] },
      date: { $gte: previousMonth, $lt: lastMonth }
    });
    
    // Verificar condições climáticas (simulado - poderia vir de API externa)
    const currentMonth = new Date().getMonth() + 1;
    const isWinter = [6, 7, 8].includes(currentMonth);
    
    if (recentCases > previousCases * 1.3 && recentCases > 5) {
      alerts.push({
        level: "high",
        title: "Alerta de Aumento de Casos",
        description: `Aumento de ${Math.round((recentCases - previousCases) / previousCases * 100)}% nos casos de doenças no último mês`
      });
    }
    
    if (isWinter) {
      const respiratoryCases = await HealthRecordModel.countDocuments({
        type: { $in: ["Doença", "Doenca"] },
        description: { $regex: /respirató|pneumonia|tosse/i },
        date: { $gte: lastMonth }
      });
      
      if (respiratoryCases > 2) {
        alerts.push({
          level: "medium",
          title: "Risco de Doenças Respiratórias",
          description: `Inverno com ${respiratoryCases} casos respiratórios no último mês. Mantenha os animais protegidos do frio e umidade.`
        });
      } else {
        alerts.push({
          level: "medium",
          title: "Prevenção para o Inverno",
          description: "Período de inverno requer atenção redobrada para doenças respiratórias"
        });
      }
    }
    
    // Verificar vacinas atrasadas
    const overdueVaccines = await HealthRecordModel.countDocuments({
      type: "Vacina",
      nextDate: { $lt: new Date() },
      status: { $ne: "completed" }
    });
    
    if (overdueVaccines > 0) {
      alerts.push({
        level: "high",
        title: "Vacinas Atrasadas",
        description: `${overdueVaccines} ${overdueVaccines === 1 ? 'vacina está' : 'vacinas estão'} com data de reforço vencida`
      });
    }
    
    // Se não houver alertas, mostrar mensagem informativa
    if (alerts.length === 0) {
      alerts.push({
        level: "low",
        title: "Situação Estável",
        description: "Não há alertas significativos no momento. Continue monitorando o rebanho."
      });
    }
    
    return res.json({ data: alerts });
  } catch (error) {
    console.error("Error in GET /analytics/predictions:", error);
    return res.json({ 
      data: [{
        level: "low",
        title: "Análise Indisponível",
        description: "Não foi possível gerar alertas preditivos no momento"
      }]
    });
  }
});

// GET /analytics/overview - Dados combinados para dashboard
router.get("/overview", async (req: AuthRequest, res) => {
  try {
    const [summary, monthly, diseases, seasonal, predictions] = await Promise.all([
      fetch(`${req.protocol}://${req.get('host')}/analytics/summary`).then(r => r.json()).catch(() => ({})),
      fetch(`${req.protocol}://${req.get('host')}/analytics/monthly`).then(r => r.json()).catch(() => ({ data: [] })),
      fetch(`${req.protocol}://${req.get('host')}/analytics/diseases`).then(r => r.json()).catch(() => ({ data: [] })),
      fetch(`${req.protocol}://${req.get('host')}/analytics/seasonal`).then(r => r.json()).catch(() => ({ data: [] })),
      fetch(`${req.protocol}://${req.get('host')}/analytics/predictions`).then(r => r.json()).catch(() => ({ data: [] })),
    ]);
    
    return res.json({
      summary,
      monthly: monthly.data || [],
      diseases: diseases.data || [],
      seasonal: seasonal.data || [],
      predictions: predictions.data || []
    });
  } catch (error) {
    console.error("Error in GET /analytics/overview:", error);
    return res.status(500).json({ message: "Internal server error" });
  }
});

export default router;