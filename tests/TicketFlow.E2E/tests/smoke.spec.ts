import { test, expect } from '@playwright/test';

const expectedVersion = process.env.EXPECTED_VERSION;
const expectedSlot = process.env.EXPECTED_SLOT;

test.describe('TicketFlow Post-Deployment Smoke E2E', () => {
  test('API /api/version and /health/ready respond healthy with expected metadata', async ({ request }) => {
    const healthRes = await request.get('/health/ready');
    expect(healthRes.status()).toBe(200);
    const healthBody = await healthRes.json();
    expect(healthBody.status).toBe('Healthy');

    const versionRes = await request.get('/api/version');
    expect(versionRes.status()).toBe(200);
    const versionBody = await versionRes.json();

    if (expectedVersion) {
      expect(versionBody.version).toBe(expectedVersion);
    }
    if (expectedSlot) {
      expect(versionBody.slot).toBe(expectedSlot);
    }
  });

  test('Angular UI renders events, version, and active/target slot badge', async ({ page }) => {
    await page.goto('/');

    await expect(page.getByTestId('error-banner')).toHaveCount(0);
    const cards = page.getByTestId('event-card');
    await expect(cards).toHaveCount(3);

    if (expectedVersion) {
      await expect(page.getByTestId('app-version')).toHaveText(expectedVersion);
    }
    if (expectedSlot) {
      await expect(page.getByTestId('slot-badge')).toContainText(expectedSlot, { ignoreCase: true });
    }
  });
});
