<path>/home/andy/chapelgate/factory-tasks/cso-fix-maintenanceos-website-open-findings-20261121/repo/playwright-webkit-a11y.config.ts</path>
<type>file</type>
<content>
1: import { defineConfig, devices } from "@playwright/test";
2: 
3: export default defineConfig({
4:   testDir: "./tests/webkit-a11y",
5:   fullyParallel: true,
6:   forbidOnly: !!process.env.CI,
7:   retries: 0,
8:   workers: 1,
9:   reporter: [
10:     ["list"],
11:     ["json", { outputFile: "./playwright-report/webkit-a11y-report.json" }],
12:   ],
13:   use: {
14:     baseURL: "http://localhost:3000",
15:     trace: "on-first-retry",
16:     screenshot: "only-on-failure",
17:     video: "retain-on-failure",
18:   },
19:   webServer: {
20:     command: "npx --yes serve@14.2.8 out -l tcp://127.0.0.1:3000",
21:     url: "http://localhost:3000",
22:     reuseExistingServer: true,
23:     timeout: 120000,
24:   },
25:   projects: [
26:     {
27:       name: "webkit",
28:       use: { ...devices["Desktop Safari"] },
29:     },
30:   ],
31: });

(End of file - total 31 lines)
</content>