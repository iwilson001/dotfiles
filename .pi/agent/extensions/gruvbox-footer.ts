import { FooterComponent, type ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { foregroundAnsi, rgbColor } from "@earendil-works/pi-tui";

// Bright accents from the Gruvbox Dark Soft palette in .config/ghostty/config.
const aqua = rgbColor(142, 192, 124);
const yellow = rgbColor(250, 189, 47);
const blue = rgbColor(131, 165, 152);

export default function (pi: ExtensionAPI) {
  let restore: (() => void) | undefined;

  pi.on("session_start", (_event, ctx) => {
    if (!ctx.hasUI || restore) return;

    // setFooter replaces the whole footer. Wrap the built-in renderer instead
    // so Pi still owns the contents, warnings, and narrow-terminal layout.
    const original = FooterComponent.prototype.render;
    const render: typeof original = function (this: FooterComponent, width) {
      const lines = original.call(this, width);
      const theme = ctx.ui.theme;
      const dim = theme.getFgAnsi("dim");
      if (!dim || !lines[0]?.startsWith(dim) || !lines[1]?.startsWith(dim)) return lines;

      // Pi dims the stats and the right-aligned model separately. Leave any
      // ANSI styling inside those spans (e.g. context warnings) alone.
      const close = theme.fg("dim", "").slice(dim.length);
      const boundary = lines[1].lastIndexOf(close + dim);
      if (boundary < dim.length) return lines;

      const mode = theme.getColorMode();
      return [
        lines[0].replaceAll(dim, foregroundAnsi(aqua, mode)),
        foregroundAnsi(yellow, mode) + lines[1].slice(dim.length, boundary + close.length) +
          foregroundAnsi(blue, mode) + lines[1].slice(boundary + close.length + dim.length),
        ...lines.slice(2), // Extension statuses keep their own styling.
      ];
    };

    FooterComponent.prototype.render = render;
    restore = () => {
      if (FooterComponent.prototype.render === render) FooterComponent.prototype.render = original;
    };
  });

  pi.on("session_shutdown", () => {
    restore?.();
    restore = undefined;
  });
}
