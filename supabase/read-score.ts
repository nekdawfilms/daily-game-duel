// Supabase Edge Function "read-score". Needs the secret ANTHROPIC_API_KEY.
import Anthropic from "npm:@anthropic-ai/sdk";
import { createClient } from "npm:@supabase/supabase-js@2";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};
const reply = (body: unknown, status = 200) => Response.json(body, { status, headers: cors });

const PROMPT = `This is a screenshot of a result from one of four daily games: Krillion, Noillirk, Dartwords or Headcount.
game is "unknown" if you cannot tell. score is the player's own final total for the round, or null if you cannot read it. Never guess.
For krillion and noillirk report points; if only a distance in metres is shown, divide it by 10.
For dartwords the score is the number of guesses (darts) used, 1 to 10; missed is true if the word was not found.
For headcount report the total points, not a rank or a percentile.`;

const schema = {
  type: "object",
  properties: {
    game: { type: "string", enum: ["krillion", "noillirk", "dartwords", "headcount", "unknown"] },
    score: { anyOf: [{ type: "number" }, { type: "null" }] },
    missed: { type: "boolean" },
  },
  required: ["game", "score", "missed"],
  additionalProperties: false,
};

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });

  // Only the two players may spend the API key.
  const keys = Deno.env.get("SUPABASE_PUBLISHABLE_KEYS");
  const key = keys ? JSON.parse(keys).default : Deno.env.get("SUPABASE_ANON_KEY")!;
  const auth = req.headers.get("Authorization") ?? "";
  const supabase = createClient(Deno.env.get("SUPABASE_URL")!, key, { global: { headers: { Authorization: auth } } });
  const { data: { user } } = await supabase.auth.getUser(auth.replace("Bearer ", ""));
  if (!user) return reply({ error: "Sign in first." }, 401);
  const { data: player } = await supabase.from("players").select("slot").eq("user_id", user.id).maybeSingle();
  if (!player) return reply({ error: "Not one of the two players." }, 403);

  const { image } = await req.json().catch(() => ({}));
  if (typeof image !== "string" || image.length > 3_000_000) return reply({ error: "Send one screenshot under 2 MB." }, 400);

  try {
    const message = await new Anthropic().messages.create({
      model: "claude-haiku-5-5",
      max_tokens: 4000,
      output_config: { effort: "low", format: { type: "json_schema", schema } },
      messages: [{
        role: "user",
        content: [
          { type: "image", source: { type: "base64", media_type: "image/jpeg", data: image } },
          { type: "text", text: PROMPT },
        ],
      }],
    });
    const text = message.content.find((b) => b.type === "text");
    if (message.stop_reason !== "end_turn" || text?.type !== "text") return reply({ error: "Couldn't read it." }, 502);
    return reply(JSON.parse(text.text));
  } catch (error) {
    console.error(error instanceof Anthropic.APIError ? `Claude API ${error.status}: ${error.message}` : error);
    return reply({ error: "Couldn't read it." }, 502);
  }
});
