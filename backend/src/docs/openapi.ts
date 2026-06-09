/* eslint-disable @typescript-eslint/no-explicit-any */

// OpenAPI 3.x spec resumida para exposição no Swagger UI.

export const openApiSpec: any = {
  openapi: "3.0.0",
  info: {
    title: "AgroTech API",
    version: "1.0.0",
    description:
      "API do AgroTech para gerenciamento bovino, registros de saúde e diagnóstico baseado em sintomas.",
  },
  servers: [
    {
      url: `http://localhost:${process.env.PORT || 3000}`,
      description: "Ambiente de desenvolvimento",
    },
  ],
  components: {
    securitySchemes: {
      BearerAuth: {
        type: "http",
        scheme: "bearer",
        bearerFormat: "JWT",
      },
    },
    schemas: {
      User: {
        type: "object",
        properties: {
          id: { type: "string" },
          name: { type: "string" },
          email: { type: "string", format: "email" },
        },
      },
      LoginRequest: {
        type: "object",
        required: ["email", "password"],
        properties: {
          email: { type: "string", format: "email" },
          password: { type: "string" },
        },
      },
      LoginResponse: {
        type: "object",
        properties: {
          token: { type: "string" },
          user: { $ref: "#/components/schemas/User" },
        },
      },
      RegisterRequest: {
        type: "object",
        required: ["name", "email", "password"],
        properties: {
          name: { type: "string" },
          email: { type: "string", format: "email" },
          password: { type: "string" },
        },
      },
      Animal: {
        type: "object",
        properties: {
          _id: { type: "string" },
          identifier: { type: "string" },
          name: { type: "string" },
          breed: { type: "string" },
          farm: { type: "string" },
          birthDate: { type: "string", format: "date-time" },
          createdAt: { type: "string", format: "date-time" },
        },
      },
      CreateAnimalRequest: {
        type: "object",
        required: ["identifier"],
        properties: {
          identifier: { type: "string" },
          name: { type: "string" },
          breed: { type: "string" },
          farm: { type: "string" },
          birthDate: { type: "string", format: "date-time" },
        },
      },
      HealthRecord: {
        type: "object",
        properties: {
          _id: { type: "string" },
          animalId: { type: "string" },
          type: { type: "string", enum: ["Doença", "Praga", "Outro"] },
          description: { type: "string" },
          date: { type: "string", format: "date-time" },
          createdAt: { type: "string", format: "date-time" },
        },
      },
      CreateHealthRecordRequest: {
        type: "object",
        required: ["animalIdentifier", "type", "description", "date"],
        properties: {
          animalIdentifier: { type: "string" },
          type: { type: "string", enum: ["Doença", "Praga", "Outro"] },
          description: { type: "string" },
          date: { type: "string", format: "date-time" },
        },
      },
      Question: {
        type: "object",
        properties: {
          key: { type: "string" },
          question: { type: "string" },
          description: { type: "string" },
        },
      },
      DiagnoseRequest: {
        type: "object",
        required: ["symptoms"],
        properties: {
          symptoms: {
            type: "array",
            items: { type: "string" },
          },
          excludedSymptoms: {
            type: "array",
            items: { type: "string" },
          },
        },
      },
      ErrorResponse: {
        type: "object",
        properties: {
          message: { type: "string" },
        },
      },
      DiagnosisSuggestion: {
        type: "object",
        properties: {
          id: { type: "string" },
          name: { type: "string" },
          symptoms: {
            type: "array",
            items: { type: "string" },
          },
          probability: { type: "number", format: "float" },
          score: { type: "integer" },
        },
      },
      AnalysisHistoryRequest: {
        type: "object",
        required: ["initialInput", "suggestions", "chatMessages"],
        properties: {
          initialInput: { type: "string" },
          selectedSymptoms: {
            type: "array",
            items: { type: "string" },
          },
          excludedSymptoms: {
            type: "array",
            items: { type: "string" },
          },
          suggestions: {
            type: "array",
            items: { $ref: "#/components/schemas/DiagnosisSuggestion" },
          },
          finalDiagnosis: { type: "string" },
          chatMessages: {
            type: "array",
            items: {
              type: "object",
              properties: {
                tipo: { type: "string", enum: ["usuario", "ia"] },
                texto: { type: "string" },
                hora: { type: "string", format: "date-time" },
              },
            },
          },
        },
      },
      MessageEvent: {
        type: "object",
        properties: {
          id: { type: "string" },
          queue: { type: "string" },
          routingKey: { type: "string" },
          exchange: { type: "string" },
          payload: { type: "object", additionalProperties: true },
          status: { type: "string", enum: ["processed", "invalid"] },
          error: { type: "string" },
          consumedAt: { type: "string", format: "date-time" },
        },
      },
    },
  },
  paths: {
    "/health": {
      get: {
        summary: "Verifica o status da API",
        responses: {
          "200": {
            description: "API saudável",
          },
        },
      },
    },
    "/auth/register": {
      post: {
        summary: "Registrar um novo usuário",
        requestBody: {
          required: true,
          content: {
            "application/json": {
              schema: { $ref: "#/components/schemas/RegisterRequest" },
            },
          },
        },
        responses: {
          "201": {
            description: "Usuário criado",
            content: {
              "application/json": {
                schema: { $ref: "#/components/schemas/User" },
              },
            },
          },
          "400": { description: "Dados inválidos" },
          "409": { description: "Usuário já existe" },
        },
      },
    },
    "/auth/login": {
      post: {
        summary: "Autenticar usuário",
        requestBody: {
          required: true,
          content: {
            "application/json": {
              schema: { $ref: "#/components/schemas/LoginRequest" },
            },
          },
        },
        responses: {
          "200": {
            description: "Login bem-sucedido",
            content: {
              "application/json": {
                schema: { $ref: "#/components/schemas/LoginResponse" },
              },
            },
          },
          "401": { description: "Credenciais inválidas" },
        },
      },
    },
    "/animals": {
      get: {
        summary: "Listar animais",
        security: [{ BearerAuth: [] }],
        responses: {
          "200": {
            description: "Lista de animais",
            content: {
              "application/json": {
                schema: {
                  type: "object",
                  properties: {
                    data: {
                      type: "array",
                      items: { $ref: "#/components/schemas/Animal" },
                    },
                  },
                },
              },
            },
          },
          "401": { description: "Não autenticado" },
        },
      },
      post: {
        summary: "Criar animal",
        security: [{ BearerAuth: [] }],
        requestBody: {
          required: true,
          content: {
            "application/json": {
              schema: { $ref: "#/components/schemas/CreateAnimalRequest" },
            },
          },
        },
        responses: {
          "201": {
            description: "Animal criado",
            content: {
              "application/json": {
                schema: { $ref: "#/components/schemas/Animal" },
              },
            },
          },
          "400": { description: "Dados inválidos" },
          "409": { description: "Identificador duplicado" },
        },
      },
    },
    "/animals/{id}": {
      get: {
        summary: "Buscar um animal pelo ID",
        security: [{ BearerAuth: [] }],
        parameters: [
          {
            name: "id",
            in: "path",
            required: true,
            schema: { type: "string" },
          },
        ],
        responses: {
          "200": {
            description: "Animal encontrado",
            content: {
              "application/json": {
                schema: { $ref: "#/components/schemas/Animal" },
              },
            },
          },
          "404": {
            description: "Animal não encontrado",
            content: {
              "application/json": { schema: { $ref: "#/components/schemas/ErrorResponse" } },
            },
          },
        },
      },
    },
    "/health-records": {
      post: {
        summary: "Registrar ocorrência de saúde",
        security: [{ BearerAuth: [] }],
        requestBody: {
          required: true,
          content: {
            "application/json": {
              schema: {
                $ref: "#/components/schemas/CreateHealthRecordRequest",
              },
            },
          },
        },
        responses: {
          "201": {
            description: "Registro criado",
            content: {
              "application/json": {
                schema: { $ref: "#/components/schemas/HealthRecord" },
              },
            },
          },
          "400": { description: "Dados inválidos" },
          "404": { description: "Animal não encontrado" },
        },
      },
    },
    "/health-records/animal/{identifier}": {
      get: {
        summary: "Listar ocorrências de saúde de um animal",
        security: [{ BearerAuth: [] }],
        parameters: [
          {
            name: "identifier",
            in: "path",
            required: true,
            schema: { type: "string" },
          },
        ],
        responses: {
          "200": {
            description: "Lista de registros para o animal",
            content: {
              "application/json": {
                schema: {
                  type: "array",
                  items: { $ref: "#/components/schemas/HealthRecord" },
                },
              },
            },
          },
          "404": { description: "Animal não encontrado" },
        },
      },
    },
    "/analytics/questions": {
      get: {
        summary: "Listar perguntas de sintomas disponíveis",
        security: [{ BearerAuth: [] }],
        responses: {
          "200": {
            description: "Perguntas carregadas com sucesso",
            content: {
              "application/json": {
                schema: {
                  type: "object",
                  properties: {
                    questions: {
                      type: "array",
                      items: { $ref: "#/components/schemas/Question" },
                    },
                  },
                },
              },
            },
          },
        },
      },
    },
    "/analytics/diagnose": {
      post: {
        summary: "Calcular diagnósticos prováveis com base em sintomas",
        security: [{ BearerAuth: [] }],
        requestBody: {
          required: true,
          content: {
            "application/json": {
              schema: { $ref: "#/components/schemas/DiagnoseRequest" },
            },
          },
        },
        responses: {
          "200": {
            description: "Sugestões de diagnóstico retornadas",
            content: {
              "application/json": {
                schema: {
                  type: "object",
                  properties: {
                    symptoms: {
                      type: "array",
                      items: { type: "string" },
                    },
                    suggestions: {
                      type: "array",
                      items: {
                        $ref: "#/components/schemas/DiagnosisSuggestion",
                      },
                    },
                  },
                },
              },
            },
          },
          "400": { description: "Lista de sintomas inválida" },
        },
      },
    },
    "/analytics/history": {
      get: {
        summary: "Listar histórico de análises do chat IA",
        responses: {
          "200": {
            description: "Histórico retornado",
          },
        },
      },
      post: {
        summary: "Salvar análise concluída do chat IA",
        requestBody: {
          required: true,
          content: {
            "application/json": {
              schema: { $ref: "#/components/schemas/AnalysisHistoryRequest" },
            },
          },
        },
        responses: {
          "201": { description: "Histórico salvo com sucesso" },
          "400": { description: "Payload inválido" },
        },
      },
    },
    "/analytics/message-events": {
      get: {
        summary: "Listar eventos de mensageria consumidos",
        parameters: [
          {
            name: "page",
            in: "query",
            required: false,
            schema: { type: "integer", default: 1 },
          },
          {
            name: "limit",
            in: "query",
            required: false,
            schema: { type: "integer", default: 20 },
          },
        ],
        responses: {
          "200": { description: "Eventos retornados com paginação" },
        },
      },
    },
  },
};

