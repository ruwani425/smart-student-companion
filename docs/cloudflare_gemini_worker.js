/**
 * Cloudflare Worker Proxy for Smart Student Companion (Gemini AI)
 *
 * Keeps your GEMINI_API_KEY 100% hidden on Cloudflare's servers
 * instead of inside your Flutter APK or GitHub repository.
 *
 * Deploy Steps (Free Tier - 100,000 requests/day):
 * 1. Go to https://dash.cloudflare.com -> Workers & Pages -> Create Worker.
 * 2. Paste this code and click Deploy.
 * 3. Go to Worker Settings -> Variables & Secrets -> Add Secret:
 *    Name: GEMINI_API_KEY   Value: <your Google AI Studio key>
 * 4. Copy your Worker URL (e.g. https://student-bot.yourname.workers.dev)
 *    and paste it into Smart Student Companion -> AI Study Assistant -> AI Setup.
 */
export default {
  async fetch(request, env) {
    if (request.method === "OPTIONS") {
      return new Response(null, {
        headers: {
          "Access-Control-Allow-Origin": "*",
          "Access-Control-Allow-Methods": "POST, OPTIONS",
          "Access-Control-Allow-Headers": "Content-Type",
        },
      });
    }

    if (request.method !== "POST") {
      return new Response(JSON.stringify({ error: "Method not allowed" }), {
        status: 405,
        headers: { "Content-Type": "application/json" },
      });
    }

    try {
      const { message, context } = await request.json();
      if (!message || typeof message !== "string") {
        return new Response(JSON.stringify({ error: "Missing message" }), {
          status: 400,
          headers: { "Content-Type": "application/json" },
        });
      }

      if (!env.GEMINI_API_KEY) {
        return new Response(
          JSON.stringify({ error: "GEMINI_API_KEY secret is missing in Cloudflare" }),
          {
            status: 500,
            headers: {
              "Content-Type": "application/json",
              "Access-Control-Allow-Origin": "*",
            },
          }
        );
      }

      const apiUrl =
        "https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash-lite:generateContent?key=" +
        env.GEMINI_API_KEY;

      const geminiResponse = await fetch(apiUrl, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          systemInstruction: {
            parts: [
              {
                text:
                  "You are a helpful university Study Assistant inside the Smart Student Companion app. " +
                  "Use this student context when relevant:\n" +
                  (context || "No context provided"),
              },
            ],
          },
          contents: [{ role: "user", parts: [{ text: message }] }],
        }),
      });

      const data = await geminiResponse.json();
      if (!geminiResponse.ok) {
        return new Response(
          JSON.stringify({
            error: data?.error?.message || "Gemini API error",
            status: geminiResponse.status,
          }),
          {
            status: 502,
            headers: {
              "Content-Type": "application/json",
              "Access-Control-Allow-Origin": "*",
            },
          }
        );
      }

      const reply = data?.candidates?.[0]?.content?.parts?.[0]?.text;
      if (!reply) {
        return new Response(JSON.stringify({ error: "Empty Gemini reply" }), {
          status: 502,
          headers: {
            "Content-Type": "application/json",
            "Access-Control-Allow-Origin": "*",
          },
        });
      }

      return new Response(JSON.stringify({ reply }), {
        headers: {
          "Content-Type": "application/json",
          "Access-Control-Allow-Origin": "*",
        },
      });
    } catch (err) {
      return new Response(JSON.stringify({ error: "Upstream error" }), {
        status: 500,
        headers: { "Content-Type": "application/json" },
      });
    }
  },
};
