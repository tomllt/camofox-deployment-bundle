#!/usr/bin/env node

const endpoint = process.env.MCP_ENDPOINT || "http://127.0.0.1:3100/mcp";
const apiKey = process.env.MCP_API_KEY;

if (!apiKey) {
  console.error("MCP_API_KEY is required");
  process.exit(1);
}

const [method, paramsJson = "{}"] = process.argv.slice(2);

if (!method) {
  console.error("Usage: node scripts/mcp-http-client.mjs <method> [paramsJson]");
  process.exit(1);
}

let params;
try {
  params = JSON.parse(paramsJson);
} catch (error) {
  console.error(`Invalid params JSON: ${error instanceof Error ? error.message : String(error)}`);
  process.exit(1);
}

const body = {
  jsonrpc: "2.0",
  id: Date.now(),
  method,
  params
};

const response = await fetch(endpoint, {
  method: "POST",
  headers: {
    Authorization: `Bearer ${apiKey}`,
    Accept: "application/json, text/event-stream",
    "Content-Type": "application/json"
  },
  body: JSON.stringify(body)
});

const text = await response.text();

if (!response.ok) {
  console.error(text);
  process.exit(1);
}

const dataLine = text
  .split(/\r?\n/)
  .find((line) => line.startsWith("data: "));

if (!dataLine) {
  console.error(text);
  process.exit(1);
}

const payload = JSON.parse(dataLine.slice(6));
console.log(JSON.stringify(payload, null, 2));
