import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { corsHeaders } from "https://deno.land/x/cors@v1.2.2/mod.ts";

const json = (data: unknown, status = 200) =>
  new Response(JSON.stringify(data), { status, headers: { ...corsHeaders, "Content-Type": "application/json" } });

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const url = Deno.env.get("SUPABASE_URL");
  const anon = Deno.env.get("SUPABASE_ANON_KEY");
  if (!url || !anon) return json({ error: "Backend environment is not configured" }, 500);

  const path = new URL(req.url).pathname.split("/").filter(Boolean).pop();
  if (req.method === "POST" && path === "leads") {
    let body: Record<string, unknown>;
    try { body = await req.json(); } catch { return json({ error: "Invalid JSON body" }, 400); }
    const name = String(body.name ?? "").trim();
    const phone = String(body.phone ?? "").trim();
    const type = String(body.type ?? "").trim();
    const message = String(body.message ?? "").trim();
    const email = body.email ? String(body.email).trim() : null;
    if (!name || !phone || !type || !message) return json({ error: "name, phone, type, and message are required" }, 422);
    if (name.length > 120 || phone.length > 40 || message.length > 5000) return json({ error: "Input exceeds allowed length" }, 422);

    // Use caller's anon context; table RLS allows public lead submissions only.
    const supabase = createClient(url, anon);
    const { data, error } = await supabase.from("leads").insert({ name, phone, type, message, email, status: "new" }).select("id").single();
    if (error) return json({ error: "Unable to save lead" }, 400);
    return json({ ok: true, lead_id: data.id }, 201);
  }
  return json({ error: "Route not found" }, 404);
});