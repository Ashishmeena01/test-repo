import { defineConfig } from "eslint/config";




const config = defineConfig({
  ignores: ["node_modules/**", "dist/**", "coverage/**"],
  files: ["**/*.{js,mjs,cjs}"],
  languageOptions: {
    ecmaVersion: "latest",
    sourceType: "module",
  },
  rules: {
    "no-debugger": "error",
    "no-duplicate-imports": "error",
    "no-unreachable": "error",
    "no-unused-vars": ["warn", { argsIgnorePattern: "^_", varsIgnorePattern: "^_" }],
    "prefer-const": "error",
    eqeqeq: ["error", "always"],
  },
});


// console.log(config)
export default config;