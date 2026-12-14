import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

// Catch common literal invocations. This is a guardrail, not a shell parser or sandbox.
const word = String.raw`(?:"[^"\n]*"|'[^'\n]*'|[^\s"';&|()<>{}])+`;
const gitPush = new RegExp([
  /(?:^|[;\n&|(){}`])[ \t]*/.source,
  String.raw`(?:(?:if|then|elif|else|while|until|do|!|command|exec|env)[ \t]+|[A-Za-z_][A-Za-z_0-9]*=(?:${word})?[ \t]+)*`,
  String.raw`(?:git|[^\s"';&|()<>]*/git|"(?:[^"\n]*/)?git"|'(?:[^'\n]*/)?git')[ \t]+`,
  String.raw`(?:(?:-C|-c|--git-dir|--work-tree|--namespace|--config-env)[ \t]+${word}[ \t]+|-${word}[ \t]+)*`,
  String.raw`(?:push|"push"|'push')(?=$|[\s;&|()<>}])`,
].join(""));

const reason = "git push is blocked in Pi. Ask the user to push from their terminal.";
const isPush = (command: string) => gitPush.test(command.replace(/\\\n/g, ""));

export default function (pi: ExtensionAPI) {
  pi.on("tool_call", (event) => {
    if (event.toolName === "bash" && typeof event.input.command === "string" && isPush(event.input.command)) {
      return { block: true, reason };
    }
  });

  pi.on("user_bash", (event) => {
    if (isPush(event.command)) {
      return { result: { output: reason, exitCode: 1, cancelled: false, truncated: false } };
    }
  });
}
