require('dotenv').config();

console.log("Verificando MONGODB_URI:");
const uri = process.env.MONGODB_URI;

if (!uri) {
    console.error("❌ MONGODB_URI não encontrada no arquivo .env");
    console.log("Certifique-se que o arquivo .env contém: MONGODB_URI=sua-string-de-conexao");
} else {
    console.log("✅ MONGODB_URI encontrada!");
    console.log("Primeiros 30 caracteres:", uri.substring(0, 30) + "...");
    
    // Verifica se começa com o prefixo correto
    if (uri.startsWith('mongodb://') || uri.startsWith('mongodb+srv://')) {
        console.log("✅ Formato da string está correto");
        
        // Testar conexão
        const { MongoClient } = require('mongodb');
        
        async function test() {
            try {
                console.log("\nTentando conectar ao MongoDB...");
                const client = new MongoClient(uri);
                await client.connect();
                console.log("✅ Conectado com sucesso!");
                await client.close();
            } catch (error) {
                console.error("❌ Erro ao conectar:", error.message);
            }
        }
        
        test();
    } else {
        console.error("❌ Formato inválido! A string deve começar com mongodb:// ou mongodb+srv://");
        console.log("String atual:", uri);
    }
}