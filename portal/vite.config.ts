import { defineConfig } from "vite-plus";

export default defineConfig({
  lint: {"jsPlugins":[{"name":"vite-plus","specifier":"vite-plus/oxlint-plugin"}],"rules":{"vite-plus/prefer-vite-plus-imports":"error"},"options":{"typeAware":true,"typeCheck":true}},
  staged: {
    "*.{js,jsx,ts,tsx,mjs,cjs}": [
      "eslint --fix",
      "vp fmt"
    ],
    "*.{json,md}": [
      "vp fmt"
    ]
  },
  fmt: {
    singleQuote: true,
    trailingComma: "all",
    arrowParens: "avoid",
    printWidth: 80,
    sortPackageJson: false,
    ignorePatterns: ["dist", "dist-types", "coverage", ".vscode"],
  },
});
