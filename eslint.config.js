import js from '@eslint/js';
import { defineConfig, globalIgnores } from 'eslint/config';
import playwright from 'eslint-plugin-playwright';
import tseslint from 'typescript-eslint';

// Prettier handles formatting, so no style rules are turned on here.
export default defineConfig(
    globalIgnores(['playwright-report/', 'test-results/', 'blob-report/']),
    js.configs.recommended,
    // Type-aware rules. `no-floating-promises` catches a missing `await`.
    tseslint.configs.recommendedTypeChecked,
    {
        languageOptions: {
            parserOptions: { projectService: true, tsconfigRootDir: import.meta.dirname }
        }
    },
    { files: ['**/*.js'], extends: [tseslint.configs.disableTypeChecked] },
    { files: ['tests/**/*.ts', 'fixtures/**/*.ts'], extends: [playwright.configs['flat/recommended']] }
);
