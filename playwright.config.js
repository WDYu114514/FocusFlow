const { defineConfig } = require("@playwright/test");

module.exports = defineConfig({
  testDir: "./qa/automated-tests",
  timeout: 60000,
  fullyParallel: false,
  workers: 1,
  reporter: [["list"]],
  use: {
    headless: true,
    viewport: { width: 1440, height: 960 },
    actionTimeout: 10000
  }
});
