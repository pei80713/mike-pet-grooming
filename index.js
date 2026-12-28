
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

    // 資料庫健康檢查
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
      } catch {
        return json({
          ok: false,
          database: "error"
        }, 500);
      }
    }

    // Google 登入驗證
    if (url.pathname === "/api/auth/google" && request.method === "POST") {
      try {
        const body = await request.json();
        const credential = body.credential;

        if (!credential) {
          return json({ ok: false, error: "Missing credential" }, 400);
        }

        const response = await fetch(
          "https://oauth2.googleapis.com/tokeninfo?id_token=" +
          encodeURIComponent(credential)
        );

        if (!response.ok) {
          return json({ ok: false, error: "Invalid Google token" }, 401);
        }

        const user = await response.json();

        if (
          user.aud !== env.GOOGLE_CLIENT_ID ||
          user.iss !== "https://accounts.google.com" ||
          user.email_verified !== "true" ||
          Number(user.exp) <= Math.floor(Date.now() / 1000)
        ) {
          return json({ ok: false, error: "Google verification failed" }, 401);
        }

        if (
          !env.ADMIN_EMAIL ||
          user.email.toLowerCase() !== env.ADMIN_EMAIL.toLowerCase()
        ) {
          return json({ ok: false, error: "Not authorized" }, 403);
        }

        return json({
          ok: true,
          message: "Google identity verified",
          email: user.email,
          name: user.name || ""
        });
      } catch {
        return json({ ok: false, error: "Authentication error" }, 500);
      }
    }

    // 其他 API
    if (url.pathname.startsWith("/api/")) {
      return json({ error: "API route not implemented yet." }, 404);
    }

    // 網站靜態檔案
    if (env.ASSETS) {
      return env.ASSETS.fetch(request);
    }

    return new Response("MIKE PET GROOMING");
  }
};
