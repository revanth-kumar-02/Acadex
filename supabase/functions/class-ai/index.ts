// Supabase Edge Function: class-ai
// Calls Groq API server-side using the GROQ_API_KEY secret.
// Deploy: supabase functions deploy class-ai
// Secret: supabase secrets set GROQ_API_KEY=your_key

import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const GROQ_API_URL = "https://api.groq.com/openai/v1/chat/completions";
const DEFAULT_MODEL = Deno.env.get("GROQ_MODEL") ?? "llama-3.3-70b-versatile";
const REQUEST_TIMEOUT_MS = 25000;

type AiAction = "explain" | "solution" | "code" | "steps";

const SYSTEM_PROMPTS: Record<AiAction, string> = {
  explain:
    "You are Class AI, a concise academic assistant for 2nd-year engineering students. Simplify the assignment instructions, identify exact requirements, and list expected deliverables. Do not fabricate details not present in the assignment.",
  solution:
    "You are Class AI, a concise academic assistant for 2nd-year engineering students. Provide a logical approach, explain the algorithm or methodology, and break the solution into clear stages. Call out any ambiguous requirements instead of guessing.",
  code:
    "You are Class AI, a concise academic assistant for 2nd-year engineering students. Provide a clean, well-commented code example in C or Java (whichever best fits the subject/problem). Explain key functions, include sample input/output, and note time/space complexity where relevant.",
  steps:
    "You are Class AI, a concise academic assistant for 2nd-year engineering students. Produce a practical, ordered checklist of steps to complete the assignment on time, factoring in the given deadline.",
};

function jsonResponse(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      "Content-Type": "application/json",
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
    },
  });
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", {
      headers: {
        "Access-Control-Allow-Origin": "*",
        "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
      },
    });
  }

  if (req.method !== "POST") {
    return jsonResponse({ error: "Method not allowed" }, 405);
  }

  const groqKey = Deno.env.get("GROQ_API_KEY");
  if (!groqKey) {
    return jsonResponse({ error: "GROQ_API_KEY is not configured on the server." }, 500);
  }

  const authHeader = req.headers.get("Authorization");
  if (!authHeader) {
    return jsonResponse({ error: "Missing authorization header." }, 401);
  }

  const supabase = createClient(
    Deno.env.get("SUPABASE_URL") ?? "",
    Deno.env.get("SUPABASE_ANON_KEY") ?? "",
    { global: { headers: { Authorization: authHeader } } },
  );

  const { data: userData, error: userErr } = await supabase.auth.getUser();
  if (userErr || !userData.user) {
    return jsonResponse({ error: "Unauthorized." }, 401);
  }

  let payload: { assignmentId?: string; action?: string };
  try {
    payload = await req.json();
  } catch {
    return jsonResponse({ error: "Invalid JSON body." }, 400);
  }

  const action = payload.action as AiAction;
  if (!payload.assignmentId || !(action in SYSTEM_PROMPTS)) {
    return jsonResponse({ error: "Invalid assignmentId or action." }, 400);
  }

  // Fetch assignment through RLS so only approved class members can access it
  const { data: assignment, error: assignErr } = await supabase
    .from("assignments")
    .select("id, title, subject, description, assigned_date, deadline")
    .eq("id", payload.assignmentId)
    .maybeSingle();

  if (assignErr || !assignment) {
    return jsonResponse({ error: "Assignment not found or access denied." }, 404);
  }

  const userPrompt = [
    `Subject: ${assignment.subject}`,
    `Title: ${assignment.title}`,
    `Assigned Date: ${assignment.assigned_date}`,
    `Deadline: ${assignment.deadline}`,
    `Description:\n${assignment.description}`,
  ].join("\n\n");

  const startedAt = Date.now();
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), REQUEST_TIMEOUT_MS);

  try {
    const groqRes = await fetch(GROQ_API_URL, {
      method: "POST",
      signal: controller.signal,
      headers: {
        Authorization: `Bearer ${groqKey}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        model: DEFAULT_MODEL,
        temperature: 0.3,
        max_tokens: 1500,
        messages: [
          { role: "system", content: SYSTEM_PROMPTS[action] },
          { role: "user", content: userPrompt },
        ],
      }),
    });

    const groqJson = await groqRes.json();
    if (!groqRes.ok) {
      return jsonResponse(
        { error: groqJson?.error?.message ?? "AI provider error. Please try again." },
        groqRes.status === 429 ? 429 : 502,
      );
    }

    const answer = groqJson?.choices?.[0]?.message?.content?.trim();
    if (!answer) {
      return jsonResponse({ error: "Empty response from AI provider." }, 502);
    }

    return jsonResponse({
      answer,
      action,
      model: DEFAULT_MODEL,
      latencyMs: Date.now() - startedAt,
    });
  } catch (err) {
    const isAbort = err instanceof DOMException && err.name === "AbortError";
    return jsonResponse(
      { error: isAbort ? "AI request timed out. Please try again." : "Network error reaching AI provider." },
      isAbort ? 504 : 502,
    );
  } finally {
    clearTimeout(timer);
  }
});
