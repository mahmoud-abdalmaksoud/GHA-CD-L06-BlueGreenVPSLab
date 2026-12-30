import { defineConfig } from '@playwright/test';

const extraHTTPHeaders: Record<string, string> = {};
if (process.env.PREVIEW_TOKEN) {
  extraHTTPHeaders['X-Preview-Token'] = process.env.PREVIEW_TOKEN;
}
if (process.env.TARGET_SLOT) {
  extraHTTPHeaders['X-Target-Slot'] = process.env.TARGET_SLOT;
}

export default defineConfig({
  testDir: './tests',
  timeout: 30_000,
  retries: 1,
  reporter: [
    ['list'],
    ['json', { outputFile: 'test-results/results.json' }]
  ],
  use: {
    baseURL: process.env.BASE_URL || 'http://localhost:8080',
    extraHTTPHeaders,
    screenshot: 'only-on-failure',
    trace: 'retain-on-failure'
  }
});
