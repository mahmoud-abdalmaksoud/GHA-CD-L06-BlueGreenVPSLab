import fs from 'fs';

const resultsPath = 'test-results/results.json';
if (!fs.existsSync(resultsPath)) {
  console.log('### Playwright E2E Verification\n- No results.json found.');
  process.exit(0);
}

const data = JSON.parse(fs.readFileSync(resultsPath, 'utf8'));
const rows = [];
for (const suite of data.suites || []) {
  for (const child of suite.suites || [suite]) {
    for (const spec of child.specs || []) {
      const result = spec.tests?.[0]?.results?.[0];
      const status = result?.status === 'passed' ? 'PASS' : 'FAIL';
      const duration = result?.duration ?? 0;
      rows.push(`| ${spec.title} | ${status} | ${duration} ms |`);
    }
  }
}

const target = process.env.TARGET_SLOT ? `Slot \`${process.env.TARGET_SLOT}\`` : 'Default';
const md = [
  `### Playwright E2E Verification (${target} — \`${process.env.EXPECTED_VERSION || 'unspecified'}\`)`,
  '',
  '| Test Case | Status | Duration |',
  '|---|---|---|',
  ...rows,
  ''
].join('\n');

console.log(md);
