const { test, expect } = require("@playwright/test");
const path = require("node:path");
const { pathToFileURL } = require("node:url");

const APP_URL = pathToFileURL(path.resolve(__dirname, "../../FocusFlow.html")).href;

async function openApp(page) {
  await page.goto(APP_URL, { waitUntil: "load" });
  await page.waitForFunction(() => Boolean(window.FocusFlow));
  await page.waitForTimeout(250);
}

test("loads offline with no external requests or console errors", async ({ page }) => {
  const external = [];
  const errors = [];
  page.on("request", request => {
    if (/^https?:/i.test(request.url())) external.push(request.url());
  });
  page.on("pageerror", error => errors.push(error.message));
  await openApp(page);
  await expect(page).toHaveTitle(/FocusFlow/);
  expect(await page.evaluate(() => Boolean(window.FocusFlow))).toBeTruthy();
  expect(external).toEqual([]);
  expect(errors).toEqual([]);
});

test("timer starts, pauses and recovers after reload", async ({ page }) => {
  await openApp(page);
  await page.locator("#startPauseBtn").click();
  await page.waitForTimeout(1200);
  const running = await page.evaluate(() => ({
    status: FocusFlow.getState().timer.status,
    remaining: FocusFlow.getState().timer.endsAt - Date.now()
  }));
  expect(running.status).toBe("running");
  expect(running.remaining).toBeGreaterThan(0);
  expect(running.remaining).toBeLessThan(25 * 60 * 1000);

  await page.locator("#startPauseBtn").click();
  const paused = await page.evaluate(() => ({
    status: FocusFlow.getState().timer.status,
    remaining: FocusFlow.getState().timer.remainingMs
  }));
  expect(paused.status).toBe("paused");
  expect(paused.remaining).toBeGreaterThan(0);

  await page.reload({ waitUntil: "load" });
  await page.waitForFunction(() => Boolean(window.FocusFlow));
  const restored = await page.evaluate(() => ({
    status: FocusFlow.getState().timer.status,
    remaining: FocusFlow.getState().timer.remainingMs
  }));
  expect(restored.status).toBe("paused");
  expect(restored.remaining).toBeGreaterThan(0);
});

test("creates and persists a task", async ({ page }) => {
  await openApp(page);
  await page.locator("#addTaskBtn").click();
  await expect(page.locator("#taskDialog")).toBeVisible();
  await page.locator("#taskTitleInput").fill("CI smoke task");
  await page.locator("#taskStartInput").fill("08:00");
  await page.locator("#taskEndInput").fill("08:30");
  await page.locator('#taskForm button[type="submit"]').click();
  await expect(page.locator("#taskDialog")).not.toBeVisible();
  const found = await page.evaluate(() => {
    const state = FocusFlow.getState();
    return Object.values(state.plans).flat().some(task => task.title === "CI smoke task");
  });
  expect(found).toBeTruthy();
  await page.reload({ waitUntil: "load" });
  await page.waitForFunction(() => Boolean(window.FocusFlow));
  const persisted = await page.evaluate(() => {
    const state = FocusFlow.getState();
    return Object.values(state.plans).flat().some(task => task.title === "CI smoke task");
  });
  expect(persisted).toBeTruthy();
});

test("switches to dark theme and keeps it after reload", async ({ page }) => {
  await openApp(page);
  await page.locator("#settingsBtn").click();
  await expect(page.locator("#settingsDialog")).toBeVisible();
  await page.locator('[data-theme-set="dark"]').click();
  await expect(page.locator("html")).toHaveAttribute("data-theme", "dark");
  await page.reload({ waitUntil: "load" });
  await page.waitForFunction(() => Boolean(window.FocusFlow));
  await expect(page.locator("html")).toHaveAttribute("data-theme", "dark");
});

test("mobile viewport has no horizontal overflow", async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await openApp(page);
  const overflow = await page.evaluate(() => ({
    scrollWidth: document.documentElement.scrollWidth,
    viewport: window.innerWidth
  }));
  expect(overflow.scrollWidth).toBeLessThanOrEqual(overflow.viewport + 1);
  await expect(page.locator("#startPauseBtn")).toBeVisible();
});
