/**
 * Global dangerous-command guard for Pi Agent.
 * Reads ~/.agents/hooks/dangerous-patterns.txt (POSIX ERE; [:space:] -> \s).
 * Fail-open on errors so a broken patterns file does not brick every tool.
 */
import fs from "node:fs";
import os from "node:os";
import path from "node:path";

const PATTERNS_FILE = path.join(os.homedir(), ".agents", "hooks", "dangerous-patterns.txt");

function loadPatterns(): RegExp[] {
  try {
    if (!fs.existsSync(PATTERNS_FILE)) return [];
    const text = fs.readFileSync(PATTERNS_FILE, "utf8");
    const out: RegExp[] = [];
    for (const line of text.split(/\r?\n/)) {
      const t = line.trim();
      if (!t || t.startsWith("#")) continue;
      const js = t.replace(/\[:space:\]/g, "\\s");
      try {
        out.push(new RegExp(js));
      } catch {
        // skip invalid
      }
    }
    return out;
  } catch {
    return [];
  }
}

export default function (pi: any) {
  pi.on("tool_call", async (event: any, ctx: any) => {
    try {
      const name = event?.toolName || event?.name || "";
      // only shell-like tools
      if (!/bash|shell|terminal|exec|powershell|cmd/i.test(String(name)) && !event?.isShell) {
        // still check if command-like args exist for generic exec
      }
      const cmd =
        event?.input?.command ??
        event?.args?.command ??
        event?.command ??
        (typeof event?.input === "string" ? event.input : "") ??
        "";
      if (!cmd || typeof cmd !== "string") return;
      const patterns = loadPatterns();
      for (const re of patterns) {
        if (re.test(cmd)) {
          return {
            block: true,
            reason:
              "Blocked by global dangerous-command guard (~/.agents/hooks/dangerous-patterns.txt). Do not retry or work around; explain the block to the user.",
          };
        }
      }
    } catch {
      // fail open
    }
  });
}