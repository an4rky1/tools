// ============================================================================
// ФАЙЛ: main.ts
// ОПИСАНИЕ: Stub-сервер для локального тестирования DevOps-инфраструктуры
// ВЕРСИЯ: 1.0.0
// ============================================================================

const http = require("http");

const PORT = process.env.PORT || 3000;

const server = http.createServer((req, res) => {
  if (req.url === "/health") {
    res.writeHead(200, { "Content-Type": "application/json" });
    res.end(JSON.stringify({ status: "ok", service: "nestjs-stub" }));
  } else {
    res.writeHead(200, { "Content-Type": "text/plain" });
    res.end("NestJS Microservices Stub\n");
  }
});

server.listen(PORT, () => {
  console.log(`Stub server listening on port ${PORT}`);
});
