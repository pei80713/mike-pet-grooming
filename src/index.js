const json = (data, status = 200) =>
  new Response(JSON.stringify(data), {
    status,
    headers: {
      "content-type": "application/json; charset=utf-8",
      "cache-control": "no-store"
    }
  });

export default {
  async fetch(request, env) {
    const url = new URL(request.url);

    if (url.pathname === "/api/health" && request.method === "GET") {
      try {
        const result = await env.DB.prepare(
          "SELECT COUNT(*) AS total FROM sqlite_master WHERE type = 'table'"
        ).first();

        return json({
          ok: true,
          app: env.APP_NAME || "MIKE PET GROOMING",
          stage: "database_connected",
          database: "connected",
          tables: result.total
        });
      } catch (error) {
        return json({
          ok: false,
          database: "error",
          message: "Database connection failed"
        }, 500);
      }
    }

    if (url.pathname.startsWith("/api/")) {
      return json({ error: "API route not implemented yet." }, 404);
    }

    if (env.ASSETS) {
      return env.ASSETS.fetch(request);
    }

    return new Response("MIKE PET GROOMING", {
      headers: { "content-type": "text/plain; charset=utf-8" }
    });
  }
};
