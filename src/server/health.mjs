import * as Fs from "fs";
import toml from "@iarna/toml";
import { updateConfigWithEnv } from "./config.mjs";

const PROBE_TIMEOUT_MS = 3000;
const DEPENDENCIES_CACHE_MS = 30000;
const REQUIRED_DEPENDENCIES = ["router", "assets"];

const getDependencyTargets = (apiUrl) => ({
  router: { url: `${apiUrl}/health/ready` },
  router_v2: { url: `${apiUrl}/v2/health` },
  decision_engine: { url: `${apiUrl}/decision-engine/api/health` },
  recon: { url: `${apiUrl}/hyperswitch-recon-engine/health` },
  assets: {
    url: URL.parse(
      "/assets/Light/juspayHyperswitchLogoIconWithText.svg",
      apiUrl,
    )?.href,
    isHealthy: (response) =>
      response.headers.get("content-type")?.includes("image/svg+xml"),
  },
  mixpanel: {
    url: URL.parse("/mixpanel/track?verbose=1", apiUrl)?.href,
    isHealthy: (_response, body) => "status" in JSON.parse(body),
  },
});

const probe = async ({ url, isHealthy = () => true }) => {
  const startedAt = performance.now();
  const durationMs = () => Math.round(performance.now() - startedAt);
  try {
    const response = await fetch(url, {
      signal: AbortSignal.timeout(PROBE_TIMEOUT_MS),
      redirect: "error",
    });
    const body = await response.text();
    return {
      status:
        response.status === 200 && isHealthy(response, body)
          ? "healthy"
          : "unhealthy",
      http_status: response.status,
      duration_ms: durationMs(),
    };
  } catch (err) {
    return {
      status: "unhealthy",
      error: err.message,
      duration_ms: durationMs(),
    };
  }
};

const checkDependencies = async (apiUrl) => {
  const checks = Object.fromEntries(
    await Promise.all(
      Object.entries(getDependencyTargets(apiUrl)).map(
        async ([name, target]) => [name, await probe(target)],
      ),
    ),
  );
  const isHealthy = REQUIRED_DEPENDENCIES.every(
    (name) => checks[name].status === "healthy",
  );
  return { isHealthy, checks };
};

let cachedDependencies;

const getDependencies = (apiUrl) => {
  if (
    !cachedDependencies ||
    Date.now() - cachedDependencies.checkedAt > DEPENDENCIES_CACHE_MS
  ) {
    cachedDependencies = {
      checkedAt: Date.now(),
      result: checkDependencies(apiUrl),
    };
  }
  return cachedDependencies.result;
};

const errorHandler = (res, result = { error: "something went wrong" }) => {
  res.writeHead(500, { "Content-Type": "application/json" });
  res.write(JSON.stringify(result));
  res.end();
};

const checkHealth = async (res, configFilePath, indexFilePath) => {
  const output = {
    env_config: false,
    app_file: false,
    wasm_file: false,
  };

  let apiUrl;
  let isDependencyCheckEnabled = false;
  try {
    const config = toml.parse(
      Fs.readFileSync(configFilePath, { encoding: "utf8" }),
    );
    // Parsing is not enough: without an API endpoint the dashboard has no backend to call.
    // Resolve env overrides the same way configHandler does so this checks
    // the api_url the client will actually receive rather than the raw TOML value.
    const merchantConfig = updateConfigWithEnv(
      config.default ?? {},
      "default",
      "",
    );
    apiUrl = merchantConfig?.endpoints?.api_url;
    isDependencyCheckEnabled =
      merchantConfig?.features?.dev_health_dependencies === true;
    output.env_config = Boolean(apiUrl);
  } catch (err) {
    console.error(`health: unable to read config at ${configFilePath}`, err);
  }

  try {
    const data = Fs.readFileSync(indexFilePath, { encoding: "utf8" });
    output.app_file = data.includes(`<div id="app"></div>`);
    // hyperswitch emits an absolute src ("/wasm/..."), embedded a relative
    // one ("wasm/..."), accept either.
    output.wasm_file = /src="\/?wasm\/euclid\.js"/.test(data);
  } catch (err) {
    console.error(`health: unable to read index at ${indexFilePath}`, err);
  }

  const isAppHealthy = !Object.values(output).includes(false);
  const dependencies =
    apiUrl && isDependencyCheckEnabled
      ? await getDependencies(apiUrl)
      : undefined;
  output.dependencies = dependencies?.checks;

  if (!isAppHealthy || dependencies?.isHealthy === false) {
    console.error("health: readiness check failed", output);
    errorHandler(res, output);
    return;
  }

  res.writeHead(200, {
    "Content-Type": "application/json",
    "Access-Control-Allow-Origin": "*",
  });
  res.write(JSON.stringify(output));
  res.end();
};

const healthHandler = (_req, res) => {
  try {
    res.write("health is good");
    res.end();
  } catch (error) {
    console.error(error);
    errorHandler(res);
  }
};

const healthReadinessHandler = async (
  _req,
  res,
  configFilePath,
  indexFilePath,
) => {
  try {
    await checkHealth(res, configFilePath, indexFilePath);
  } catch (error) {
    console.error(error);
    errorHandler(res);
  }
};

export { healthHandler, healthReadinessHandler };
