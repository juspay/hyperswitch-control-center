const plugin = require("tailwindcss/plugin");
const defaultColors = require("tailwindcss/colors");
const fs = require("fs");
const path = require("path");

const toRgb = (hex) => {
  const value = hex.replace("#", "");
  return [0, 2, 4].map((i) => parseInt(value.substr(i, 2), 16)).join(", ");
};

const darkPalette = {
  yellow: {
    200: "#42381A",
    300: "#584717",
  },
  orange: {
    50: "#33231D",
    100: "#2E2A1C",
  },
  nd_orange: {
    50: "#33231D",
    100: "#3A2A1F",
    150: "#2B211C",
    200: "#5D3217",
  },
  nd_yellow: {
    50: "#312C1D",
    100: "#2E2A1C",
    200: "#CFA15E",
  },
  nd_gray: {
    0: "#171A21",
    25: "#1B1F27",
    50: "#1F232C",
    100: "#1C2029",
    150: "#2A2F3A",
    200: "#313744",
    300: "#444B5A",
    400: "#7D8596",
    500: "#9AA2B3",
    600: "#B4BBC8",
    700: "#D5DAE3",
    800: "#E4E8EE",
    950: "#F3F5F8",
  },
  nd_br_gray: {
    150: "#2A2F3A",
    200: "#313744",
    400: "#343A46",
    500: "#313744",
  },
  "jp-gray": {
    50: "#1B1F27",
    100: "#1F232C",
    200: "#232833",
    250: "#1B1F27",
    300: "#2A2F3A",
    400: "#3A404C",
    500: "#343A46",
    600: "#444B5A",
    700: "#A3AAB8",
    800: "#9AA2B3",
    900: "#D5DAE3",
    930: "#7D8596",
    940: "#3A404C",
    980: "#6B7280",
    lightmode_steelgray: "#3A404C",
    border_gray: "#2A2F3A",
    light_gray_bg: "#1B1F27",
  },
  grey: {
    100: "#A3AAB8",
    200: "#5B6270",
    300: "#444B5A",
    400: "#3A404C",
    700: "#E4E8EE",
    800: "#D5DAE3",
    900: "#D5DAE3",
    dark: "#E4E8EE",
    light: "#1F232C",
    outline: "#2A2F3A",
    text: "#B4BBC8",
  },
  nd_primary_blue: {
    25: "#141C2B",
    50: "#16223A",
    100: "#1B2C4D",
    200: "#24406E",
  },
  green: {
    50: "#16251E",
    100: "#142F27",
    200: "#123D2B",
  },
  red: {
    100: "#321C24",
    200: "#451E25",
  },
  purple: {
    100: "#291F3C",
  },
  blue: {
    100: "#1F232C",
    150: "#16223A",
    200: "#1B2C4D",
    800: "#141C2B",
    900: "#8DB4FF",
    background_blue: "#16223A",
    info_blue_background: "#1B1F27",
  },
  gray: {
    50: "#1B1F27",
    100: "#1F232C",
    200: "#2A2F3A",
    300: "#3A404C",
    400: "#7D8596",
    500: "#9AA2B3",
    600: "#B4BBC8",
    700: "#D5DAE3",
    800: "#E4E8EE",
    900: "#F3F5F8",
  },
};

const darkFlatColors = {
  hyperswitch_background: "#0F1117",
  light_blue_bg: "#141C2B",
};

const darkThemeVariables = {
  "--colors-background": toRgb(darkFlatColors.hyperswitch_background),
  "--sidebar-primary": toRgb("#13161D"),
  "--sidebar-text-color": toRgb("#B4BBC8"),
  "--sidebar-text-color-primary": toRgb("#66A0FF"),
  "--btn-secondary-background-color": toRgb("#252A34"),
  "--btn-secondary-text-color": toRgb("#D5DAE3"),
  "--btn-secondary-hover-background-color": toRgb("#2E3440"),
};

const darkFallbackTokens = {
  boxShadow: {
    focusBoxShadow: ["--focus-box-shadow", "0px 0px 0px 3px #1D3864"],
    cardSelectedShadow: [
      "--card-selected-shadow",
      "0px 2px 12px 0px rgba(18, 114, 249, 0.18)",
    ],
  },
  "colors.sidebar": {
    secondary: ["--sidebar-secondary", "rgb(var(--nd_gray-0))"],
    hoverColor: ["--sidebar-hover-color", "rgb(var(--nd_gray-50))"],
    borderColor: ["--sidebar-border-color", "rgb(var(--nd_gray-150))"],
  },
};

const luminance = (hex) => {
  const [r, g, b] = toRgb(hex.slice(0, 7)).split(", ").map(Number);
  return (0.2126 * r + 0.7152 * g + 0.0722 * b) / 255;
};

const darkSpriteIcons = [
  ...fs
    .readFileSync(
      path.join(__dirname, "public/hyperswitch/icons/solid.svg"),
      "utf8",
    )
    .matchAll(/<symbol[^>]*id="([^"]+)"([\s\S]*?)<\/symbol>/g),
]
  .filter(([, , body]) => {
    const iconColors = [
      ...body.matchAll(/(?:fill|stroke)="(#[0-9A-Fa-f]{6})/g),
    ].map(([, hex]) => hex);
    return (
      iconColors.length > 0 && iconColors.every((hex) => luminance(hex) < 0.35)
    );
  })
  .map(([, id]) => id);

const primaryShade = (lightness, saturation = "s") =>
  `hsl(from rgb(var(--btn-primary-background-color)) h ${saturation} calc(${lightness}))`;
const escapeClassName = (className) =>
  className.replace(/[^a-zA-Z0-9_-]/g, "\\$&");
const surface = (variable) => `rgb(var(--${variable}))`;

const darkClassOverrides = [
  ["bg-white", "backgroundColor", surface("nd_gray-0"), ":not(.rounded-full)"],
  [
    "!bg-white",
    "backgroundColor",
    `${surface("nd_gray-0")} !important`,
    ":not(.rounded-full)",
  ],
  ["bg-[#F6F6F6]", "backgroundColor", surface("nd_gray-50")],
  ["bg-jp-gray-test_credentials_bg", "backgroundColor", surface("nd_gray-25")],
  ["bg-grey-700", "backgroundColor", "rgba(0, 0, 0, var(--tw-bg-opacity, 1))"],
  ["text-black", "color", surface("nd_gray-800")],
  ["text-[#0E0E0E]", "color", surface("nd_gray-800")],
  ["text-[#0E111E]", "color", surface("nd_gray-800")],
  ["text-[#333333]", "color", surface("nd_gray-700")],
  ["text-[#344054]", "color", surface("nd_gray-700")],
  ["text-[#3B424F]", "color", surface("nd_gray-700")],
];

const withDarkTheme = (config, withOpacity) => {
  const { colors } = config.theme.extend;
  const fallbackVariables = {};
  Object.entries(darkFallbackTokens).forEach(([groupPath, tokens]) => {
    const group = groupPath
      .split(".")
      .reduce((parent, key) => parent[key], config.theme.extend);
    Object.entries(tokens).forEach(([key, [variable, darkValue]]) => {
      group[key] = `var(${variable}, ${group[key]})`;
      fallbackVariables[variable] = darkValue;
    });
  });

  const lightVariables = {};
  const darkVariables = {};
  Object.entries(darkPalette).forEach(([palette, shades]) => {
    colors[palette] = colors[palette] ?? { ...defaultColors[palette] };
    Object.entries(shades).forEach(([shade, darkHex]) => {
      const name = `--${palette}-${shade}`;
      lightVariables[name] = toRgb(
        colors[palette][shade] ?? defaultColors[palette][shade],
      );
      darkVariables[name] = toRgb(darkHex);
      colors[palette][shade] = withOpacity(name);
    });
  });
  Object.entries(darkFlatColors).forEach(([color, darkHex]) => {
    const name = `--${color}`;
    lightVariables[name] = toRgb(colors[color]);
    darkVariables[name] = toRgb(darkHex);
    colors[color] = withOpacity(name);
  });

  config.plugins.push(
    plugin(function ({ addBase }) {
      addBase({
        ":root": lightVariables,
        "html.theme-dark": {
          ...darkVariables,
          ...darkThemeVariables,
          ...fallbackVariables,
          colorScheme: "dark",
        },
        "html.theme-dark body": {
          backgroundColor: "rgb(var(--colors-background))",
        },
        "html.theme-dark .theme-light-scope": {
          ...lightVariables,
          ...Object.fromEntries(
            Object.keys(fallbackVariables).map((variable) => [
              variable,
              "initial",
            ]),
          ),
          colorScheme: "light",
          color: "rgb(var(--nd_gray-800))",
        },
        "html.theme-dark .theme-light-scope svg": {
          filter: "none",
        },
        ":where(html.theme-dark) :where(input, textarea, select)": {
          backgroundColor: "rgb(var(--nd_gray-0))",
        },
        ...Object.fromEntries(
          darkClassOverrides.map(
            ([className, property, value, selectorSuffix = ""]) => [
              `html.theme-dark .${escapeClassName(className)}${selectorSuffix}`,
              { [property]: value },
            ],
          ),
        ),
        "html.theme-dark .highcharts-axis-labels text, html.theme-dark .highcharts-axis-title, html.theme-dark .highcharts-data-label text":
          {
            fill: "rgb(var(--nd_gray-500)) !important",
            color: "rgb(var(--nd_gray-500)) !important",
          },
        "html.theme-dark .highcharts-legend-item text, html.theme-dark .highcharts-title, html.theme-dark .highcharts-subtitle":
          {
            fill: "rgb(var(--nd_gray-700)) !important",
            color: "rgb(var(--nd_gray-700)) !important",
          },
        "html.theme-dark .highcharts-grid-line, html.theme-dark .highcharts-axis-line, html.theme-dark .highcharts-tick":
          {
            stroke: "rgb(var(--nd_gray-200)) !important",
          },
        [darkSpriteIcons
          .map((id) => `html.theme-dark svg:has(> use[*|href$="#${id}"])`)
          .join(", ")]: {
          filter: "invert(1) hue-rotate(180deg)",
        },
        "html.theme-dark .loadedTable th:first-child, html.theme-dark .loadedTable .tableHeader:first-child":
          {
            backgroundColor: `${surface("nd_gray-25")} !important`,
          },
        "html.theme-dark .loadedTable td:first-child": {
          backgroundColor: `${surface("nd_gray-0")} !important`,
        },
        "html.theme-dark .loadedTable th:first-child::after, html.theme-dark .loadedTable td:first-child::after":
          {
            background: surface("nd_gray-150"),
          },
        'html.theme-dark pre[style*="background: none"]:has(> code[class^="language-"])':
          {
            filter: "invert(1) hue-rotate(180deg)",
          },
        "html.theme-dark .h-8.w-8.rounded-full.bg-white": {
          backgroundColor: surface("nd_gray-0"),
        },
        "html.theme-dark .h-8.w-8.rounded-full.bg-black": {
          backgroundColor: surface("nd_gray-800"),
          borderColor: surface("nd_gray-800"),
        },
        "html.theme-dark .h-8.w-8.rounded-full.bg-black .text-white": {
          color: surface("nd_gray-0"),
        },
        "html.theme-dark .h-8.w-8.rounded-full.border-black": {
          borderColor: surface("nd_gray-800"),
        },
        "html.theme-dark .highcharts-text-outline": {
          stroke: "transparent !important",
          fill: "transparent !important",
        },
        'html.theme-dark .highcharts-link[fill="#E4EFFF" i]': {
          fill: "rgba(145, 183, 238, 0.35)",
          fillOpacity: "1",
        },
        'html.theme-dark .highcharts-link[fill="#F7E0E0" i]': {
          fill: "rgba(236, 98, 98, 0.3)",
          fillOpacity: "1",
        },
        "html.theme-dark .highcharts-bar-series .highcharts-point, html.theme-dark .highcharts-column-series .highcharts-point, html.theme-dark .highcharts-pie-series .highcharts-point":
          {
            stroke: surface("nd_gray-0"),
          },
        "html.theme-dark .rounded-full.bg-white:has(> [data-icon])": {
          backgroundColor: surface("nd_gray-0"),
          borderColor: surface("nd_gray-200"),
          color: surface("nd_gray-700"),
        },
        "html.theme-dark .secondary-gradient-button:disabled": {
          backgroundImage: "none",
          backgroundColor: surface("nd_gray-50"),
          boxShadow: `0px 0px 0px 1px ${surface("nd_gray-150")}`,
          color: surface("nd_gray-400"),
        },
        'html.theme-dark [data-radio="false"] rect:first-of-type': {
          fill: surface("nd_gray-0"),
        },
        'html.theme-dark [data-radio="false"] rect + rect': {
          stroke: surface("nd_gray-300"),
        },
        "html.theme-dark .group\\/inlineHover.bg-white": {
          backgroundColor: "transparent",
        },
        "::view-transition-old(root), ::view-transition-new(root)": {
          animation: "none",
          mixBlendMode: "normal",
        },
        'html.theme-dark img[src$="/notfound.svg"]': {
          filter: "invert(1)",
        },
        "html.theme-dark .rounded-l-xl.bg-nd_gray-700": {
          backgroundColor: surface("nd_gray-150"),
          border: `1px solid ${surface("nd_gray-200")}`,
          borderRight: "none",
        },
        "html.theme-dark .rounded-l-xl.bg-nd_gray-700:hover": {
          backgroundColor: surface("nd_gray-200"),
        },
        "html.theme-dark mark": {
          backgroundColor: "#E6C229",
          color: surface("nd_gray-0"),
          opacity: "0.85",
        },
        "html.theme-dark .highcharts-background": {
          fill: "transparent !important",
        },
        'html.theme-dark input[class^="sc-"]:focus, html.theme-dark textarea[class^="sc-"]:focus':
          {
            backgroundColor: surface("nd_gray-0"),
            boxShadow: "var(--focus-box-shadow)",
          },
        'html.theme-dark input[class^="sc-"]:-webkit-autofill:focus': {
          boxShadow: `${surface("nd_gray-0")} 0px 0px 0px 1000px inset !important`,
        },
        "html.theme-dark .primary-gradient-button:not(:active)": {
          boxShadow: "none",
          backgroundImage: `linear-gradient(180deg, ${primaryShade("l - 7")} -5%, rgb(var(--btn-primary-background-color)) 107.5%), linear-gradient(${primaryShade("l - 7")}, ${primaryShade("l - 7")})`,
        },
        "html.theme-dark .primary-gradient-button:hover:not(:active)": {
          boxShadow: "none",
          backgroundImage: `linear-gradient(180deg, ${primaryShade("l - 7")} -5%, ${primaryShade("l - 7")} 107.5%), linear-gradient(${primaryShade("l - 3")}, ${primaryShade("l - 3")})`,
        },
        "html.theme-dark .primary-gradient-button:focus-visible": {
          boxShadow: `0px 0px 0px 3px ${primaryShade("25%", "calc(s * 0.6)")}`,
        },
        "html.theme-dark .bg-button-primary-bg.opacity-60": {
          opacity: "1",
          backgroundColor:
            "hsl(from rgb(var(--btn-primary-background-color)) h calc(s * 0.6) 25%)",
          backgroundImage: "none",
          boxShadow: "none",
          color: "hsl(from rgb(var(--btn-primary-background-color)) h s 75%)",
        },
        'html.theme-dark img[src$="/juspayHyperswitchLogoIconWithText.svg"], html.theme-dark img[src$="/juspay-logo-light.svg"]':
          {
            filter: "invert(1) hue-rotate(180deg)",
          },
      });
    }),
  );
  return config;
};

module.exports = withDarkTheme;
