import { defineConfig } from "orval";

export default defineConfig({
  devlog: {
    input: "../openapi/openapi.yaml",
    output: {
      target: "./lib/api.ts",
      client: "react-query",
      prettier: true,
      override: {
        useTypeOverInterfaces: true,
        paramsSerializerOptions: {
          qs: {
            arrayFormat: "comma",
          },
        },
      },
    },
  },
});
