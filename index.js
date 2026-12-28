const json = (data, status = 200) => new Response(JSON.stringify(data), {
  status,
  headers: { "content-type": "application/json; charset=utf-8", "cache-control": "no-store" }
});

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    if (url.pathname === "/api/health" && request.method === "GET") {
      return json({ ok: true, app: env.APP_NAME || "MIKE PET GROOMING", stage: "foundation" });
    }
    if (url.pathname.startsWith("/api/admin/")) {
      // TODO: Require verified Google OIDC session AND active admin_users allowlist entry.
      return json({ error: "Admin authentication is not configured yet." }, 501);
    }
    if (url.pathname.startsWith("/api/customer/")) {
      // TODO: Require a booking-specific high-entropy access token or verified LINE identity.
      // Never authorize customer access by phone number alone.
      return json({ error: "Customer booking access is not configured yet." }, 501);
    }
    if (url.pathname.startsWith("/api/")) {
      return json({ error: "API route not implemented yet." }, 501);
    }
    if (env.ASSETS) return env.ASSETS.fetch(request);
    return new Response("MIKE PET GROOMING API", { headers: { "content-type": "text/plain; charset=utf-8" } });
  }
};
