import { defineConfig, devices } from '@playwright/test';

export default defineConfig({
    testDir: './tests',
    fullyParallel: true,
    // Fail the CI run if a `test.only` was left in.
    forbidOnly: !!process.env.CI,
    projects: [
        { name: 'desktop', use: { ...devices['Desktop Chrome'] } },
        { name: 'android', use: { ...devices['Pixel 10'] } },
        { name: 'iphone', use: { ...devices['iPhone 17'] } }
    ]
});
