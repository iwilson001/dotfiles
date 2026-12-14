import type { ExtensionAPI, ExtensionContext } from "@earendil-works/pi-coding-agent";

// Catch common literal invocations. This is a guardrail, not a shell parser or sandbox.
const word = String.raw`(?:"[^"\n]*"|'[^'\n]*'|[^\s"';&|()<>{}])+`;
const gitCommand = [
  /(?:^|[;\n&|(){}`])[ \t]*/.source,
  String.raw`(?:(?:if|then|elif|else|while|until|do|!|command|exec|env)[ \t]+|[A-Za-z_][A-Za-z_0-9]*=(?:${word})?[ \t]+)*`,
  String.raw`(?:git|[^\s"';&|()<>]*/git|"(?:[^"\n]*/)?git"|'(?:[^'\n]*/)?git')[ \t]+`,
  String.raw`(?:(?:-C|-c|--git-dir|--work-tree|--namespace|--config-env)[ \t]+${word}[ \t]+|-${word}[ \t]+)*`,
].join("");

const token = (pattern: string) => `(?:${pattern}|"(?:${pattern})"|'(?:${pattern})')`;
const git = (pattern: string) => new RegExp(gitCommand + pattern + /(?=$|[\s;&|()<>}])/.source);
const args = String.raw`(?:[ \t]+${word})*?[ \t]+`;
const gitPush = git(token("push"));
const needsConfirmation = [
  git(token("clean") + args + token("--force|-[a-zA-Z]*f[a-zA-Z]*")),
  git(token("reset") + args + token("--hard")),
  git(token("restore")),
  git(token("checkout") + args + token("--") + String.raw`[ \t]+${word}`),
  git(token("stash") + args + token("drop|clear")),
];

async function checkCommand(command: string, ctx: ExtensionContext): Promise<string | undefined> {
  const normalized = command.replace(/\\\n/g, "");
  if (gitPush.test(normalized)) {
    return "git push is blocked in Pi. Ask the user to push from their terminal.";
  }
  if (!needsConfirmation.some((pattern) => pattern.test(normalized))) return;
  if (!ctx.hasUI) return "Destructive Git command blocked: confirmation is unavailable.";
  if (!(await ctx.ui.confirm("Run destructive Git command?", command))) {
    return "Destructive Git command blocked: not approved.";
  }
}

export default function (pi: ExtensionAPI) {
  pi.on("tool_call", async (event, ctx) => {
    if (event.toolName !== "bash" || typeof event.input.command !== "string") return;
    const reason = await checkCommand(event.input.command, ctx);
    if (reason) return { block: true, reason };
  });

  pi.on("user_bash", async (event, ctx) => {
    const reason = await checkCommand(event.command, ctx);
    if (reason) return { result: { output: reason, exitCode: 1, cancelled: false, truncated: false } };
  });
}
