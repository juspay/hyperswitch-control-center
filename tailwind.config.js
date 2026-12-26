///////////////////////////////////////////////////////////////////////////////

///  ***Reference***  ///
/// https://github.com/fbrill/dynamic-colors-in-tailwind/blob/main/utils/index.js///

///////////////////////////////////////////////////////////////////////////////
function withOpacity(variableName) {
  return ({ opacityValue }) => {
    if (opacityValue !== undefined) {
      return `rgba(var(${variableName}), ${opacityValue})`;
    }
    return `rgb(var(${variableName}))`;
  };
}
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
  "--colors-background": toRgb("#0F1117"),
  "--sidebar-primary": toRgb("#13161D"),
  "--sidebar-text-color": toRgb("#B4BBC8"),
  "--sidebar-text-color-primary": toRgb("#66A0FF"),
  "--sidebar-secondary": "rgb(var(--nd_gray-0))",
  "--card-selected-shadow": "0px 2px 12px 0px rgba(18, 114, 249, 0.18)",
  "--focus-box-shadow": "0px 0px 0px 3px #1D3864",
  "--sidebar-hover-color": "rgb(var(--nd_gray-50))",
  "--sidebar-border-color": "rgb(var(--nd_gray-150))",
  "--btn-secondary-background-color": toRgb("#252A34"),
  "--btn-secondary-text-color": toRgb("#D5DAE3"),
  "--btn-secondary-hover-background-color": toRgb("#2E3440"),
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
const surface = (variable) => `rgb(var(--${variable}))`;

const darkClassOverrides = [
  ["bg-white:not(.rounded-full)", "backgroundColor", surface("nd_gray-0")],
  [
    "!bg-white:not(.rounded-full)",
    "backgroundColor",
    `${surface("nd_gray-0")} !important`,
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

const config = {
  darkMode: "class",
  content: ["./src/**/*.js"],
  theme: {
    fontFamily: {
      "inter-style": '"InterDisplay"',
      "jetbrains-mono": '"JetBrains Mono"',
    },
    extend: {
      screens: {
        mobile: "28.125rem",
        tablet: "93.75rem",
        laptop: "67.5rem",
        desktop: "118.75rem",
      },
      backgroundImage: {
        "dot-pattern": "radial-gradient(#d9dee7 1px, transparent 1px)",
      },
      backgroundSize: {
        "dot-pattern-size": "16px 16px",
      },
      scale: {
        78: "0.78",
        400: "4",
      },
      margin: {
        "15-px": "15px",
        "300-px": "300px",
      },
      height: {
        "1.1-rem": "1.125rem",
        "5-rem": "5rem",
        "6-rem": "6rem",
        "7-rem": "7rem",
        "8-rem": "8rem",
        "9.5-rem": "9.5rem",
        "12.5-rem": "12.5rem",
        "14-rem": "14rem",
        "22-rem": "22rem",
        "25-rem": "25rem",
        "30-rem": "30rem",
        "35-rem": "35rem",
        "40-rem": "40rem",
        "45-rem": "45rem",
        "48-rem": "48rem",
        "50-rem": "50rem",
        "4-per": "4%",
        "8-per": "8%",
        "11-per": "11%",
        "93-per": "93%",
        "80-vh": "80vh",
        "85-vh": "85vh",
        "30-vh": "30vh",
        "40-vh": "40vh",
        "48-vh": "48vh",
        "55-vh": "55vh",
        "62-vh": "62vh",
        "75-vh": "75vh",
        "50-px": "50px",
        "68-px": "68px",
        "84-px": "84px",
        "120-px": "120px",
        "130-px": "130px",
        "195-px": "195px",
        "344-px": "344px",
        "400-px": "400px",
        "460-px": "460px",
        "540-px": "540px",
        "590-px": "590px",
        "650-px": "650px",
        "700-px": "700px",
        "774-px": "774px",
        "840-px": "840px",
        "890-px": "890px",
        "12.5-rem": "12.5rem",
        onBoardingSupplier: "calc(100vh - 300px)",
        modalContentHeight: "calc(100vh - 140px)",
      },
      padding: {
        "2-px": "2px",
      },
      minWidth: {
        "25-rem": "25rem",
        "76-px": "76px",
      },
      maxHeight: {
        "15-rem": "15rem",
        "25-rem": "25rem",
        "30-rem": "30rem",
        "750-px": "750px",
        "890-px": "890px",
        "62-vh": "62vh",
        "68-vh": "68vh",
        "74-vh": "74vh",
        "85-vh": "85vh",
      },
      minHeight: {
        "500-px": "500px",
        "40-rem": "40rem",
        "50-vh": "50vh",
        "80-vh": "80vh",
      },
      zIndex: {
        "above-blend-menu": "1200",
        popup: "1300",
      },
      inset: {
        "3-px": "3px",
        "5-px": "5px",
        "76-px": "76px",
        "120-px": "120px",
        "180-px": "180px",
        "500-px": "500px",
        "10-per": "10%",
        "16-per": "16%",
        "26-per": "26%",
      },
      letterSpacing: {
        compressed: "-2px",
        condensed: "-1px",
        normal: "0px",
        expanded: "1px",
        extended: "2px",
      },
      width: {
        "1-px": "1px",
        "3-px": "3px",
        "90-px": "90px",
        100: "25rem",
        133: "35rem",
        200: "58rem",
        150: "9.375rem",
        "1.1-rem": "1.125rem",
        "7-rem": "7-rem",
        "10-rem": "10rem",
        "13.5-rem": "13.5rem",
        "18-rem": "18rem",
        "22-rem": "22rem",
        "77-rem": "77rem",
        "30-rem": "30rem",
        "10.25-rem": "10.25rem",
        "89.5-per": "89.5%",
        "104-px": "104px",
        "137-px": "137px",
        "145-px": "145px",
        "147-px": "147px",
        "267-px": "267px",
        "298-px": "298px",
        "334-px": "334px",
        "420-px": "420px",
        "440-px": "440px",
        "499-px": "499px",
        "540-px": "540px",
        "500-px": "500px",
        "749-px": "749px",
        "960-px": "960px",
        "1034-px": "1034px",
        "306-px": "306px",
        modalOverlay: "calc(100vw + 7rem)",
        pageWidth11: "75rem",
        standardPageWidth: "67.5rem",
      },
      gap: {
        "72-px": "72px",
      },
      maxWidth: {
        fixedPageWidth: "120rem",
        860: "860px",
        600: "600px",
        700: "700px",
        800: "800px",
        400: "400px",
        325: "325px",
        250: "250px",
        200: "200px",
        "40-per": "40%",
      },
      lineHeight: {
        14: "14px",
        17: "17px",
        18: "18px",
        20: "20px",
        21: "21px",
        24: "24px",
        26: "26px",
        32: "32px",
        38: "38px",
        46: "46px",
        56: "56px",
        60: "60px",
        64: "64px",
        70: "70px",
        78: "78px",
      },
      blur: {
        xs: "0.2px",
      },
      borderWidth: {
        1.5: "1.5px",
        "20-px": "20px",
      },
      boxShadow: {
        generic_shadow: "0 2px 5px 0 rgba(0, 0, 0, 0.12)",
        generic_shadow_dark: "0px 2px 5px 0 rgba(0, 0, 0, 0.78)",
        side_shadow: "0 4px 4px rgba(0, 0, 0, 0.25)",
        hyperswitch_box_shadow: "0 2px 8px 0px rgba(0,0,0,0.08)",
        checklistShadow: "-2px -4px 12px 0px rgba(0,0,0,0.11)",
        sidebarShadow: "0 -2px 12px 0 rgba(0, 0, 0, 0.06)",
        connectorTagShadow: "0px 1px 4px 2px rgba(0, 0, 0, 0.06)",
        boxShadowMultiple:
          "2px -2px 24px 0px rgba(0, 0, 0, 0.04), -2px 2px 24px 0px rgba(0, 0, 0, 0.02)",
        homePageBoxShadow: "0px 2px 16px 2px rgba(51, 51, 51, 0.16)",
        focusBoxShadow:
          "var(--focus-box-shadow, 0px 1px 2px 0px rgba(0, 0, 0, 0.05), 0px 0px 0px 4px rgba(232, 243, 255, 1))",
        cardShadow: "0px 2px 2px 0px rgba(0, 0, 0, 0.04)",
        rightDrawerShadow:
          "0px 4px 6px 0px rgba(0,0,0,0.05) , 0px 10px 15px -3px rgba(16,24,40,0.1)",
        cardSelectedShadow:
          "var(--card-selected-shadow, 0px 3px 16px 3px rgba(190, 219, 255, 0.6))",
      },
      fontSize: {
        base: "var(--base-font-size)",
        heading: "var(--base-heading-font-size)",
        "fs-8": "8px",
        "fs-10": "10px",
        "fs-11": "11px",
        "fs-12": "12px",
        "fs-13": "13px",
        "fs-14": "14px",
        "fs-15": "15px",
        "fs-16": "16px",
        "fs-18": "18px",
        "fs-20": "20px",
        "fs-24": "24px",
        "fs-28": "28px",
        "fs-32": "32px",
        "fs-48": "48px",
        "fs-56": "56px",
        "fs-64": "64px",
        "fs-72": "72px",
      },
      colors: {
        primary: {
          DEFAULT: withOpacity("--colors-primary"),
          custom: "#006DF9",
        },
        secondary: {
          DEFAULT: withOpacity("--colors-secondary"),
          hover: withOpacity("--btn-secondary-hover-background-color"),
        },
        sidebar: {
          DEFAULT: withOpacity("--sidebar-primary"),
          primary: withOpacity("--sidebar-primary"),
          textColor: withOpacity("--sidebar-text-color"),
          textColorPrimary: withOpacity("--sidebar-text-color-primary"),
          secondary: `var(--sidebar-secondary, hsl(from rgb(var(--sidebar-primary)) h s calc(l + 10) / 1))`, //color for dropdowns in sidebar
          hoverColor: `var(--sidebar-hover-color, hsl(from rgb(var(--sidebar-primary)) h s calc(l - 4) / 0.5))`,
          borderColor: `var(--sidebar-border-color, hsl(from rgb(var(--sidebar-primary)) h s calc(l - 8) / 1))`,
        },

        background: {
          DEFAULT: withOpacity("--colors-background"),
        },
        typography: {
          DEFAULT: withOpacity("--base-text-color"),
          link: withOpacity("--base-link-color"),
          link_hover: withOpacity("--base-link-hover-color"),
        },
        button: {
          primary: {
            bg: withOpacity("--btn-primary-background-color"),
            text: withOpacity("--btn-primary-text-color"),
            hoverbg: withOpacity("--btn-primary-hover-background-color"),
          },
          secondary: {
            bg: withOpacity("--btn-secondary-background-color"),
            text: withOpacity("--btn-secondary-text-color"),
            hoverbg: withOpacity("--btn-secondary-hover-background-color"),
          },
        },
        outline: withOpacity("--borders-border-color"),
        blue: {
          100: "#F1F2F4",
          150: "#E6F7FF",
          200: "#DAECFF",
          300: "#BED4F0",
          400: "#006DF9CC",
          500: "#006DF9",
          600: "#005ED6",
          700: "#66A9FF",
          800: "#F5F9FF",
          810: "#B9D3F8",
          811: "#0069FD",
          812: "#1B85FF",
          820: "#37476C",
          830: "#465B8B",
          840: "#303E5F",
          background_blue: "#EAEEF9",
          info_blue_background: "#F6F8FA",
          light: "#5AAAE3",
        },
        grey: {
          0: "#FEFEFE",
          100: "#666666",
          200: "#B9BABC",
          300: "#CCCCCC",
          400: "#D1D5DB",
          700: "#151A1F",
          800: "#383838",
          900: "#333333",
          dark: "#1E1E1E",
          light: "#F6F6F6",
          medium: "#A0A0A0",
          outline: "#E5E5E5",
          text: "#474D59",
        },
        green: {
          50: "#EFF4EF",
          100: "#F6FFED",
          200: "#E7F8F0",
          500: "#108548",
          600: "#B8D1B4",
          700: "#6CB851",
          800: "#0E9255",
          950: "#79A779",
          960: "#3A833A",
          success_page_bg: "#E8FDF2",
          accepted_green_800: "#39934F",
          dark: "#12B76A",
          light: "#0E92551A",
          status: "#2DA160",
        },
        orange: {
          100: "#FFFBE6",
          400: "#C17D10",
          500: "#E07E41",
          600: "#FDD4B6",
          950: "#D88B54",
          960: "#E89519",
          border_orange: "#eea23640",
          warning_background_orange: "#eea2361a",
          warning_text_orange: "#EEA236",
          status: "#D99530",
          light: "#E9BE74",
        },
        red: {
          DEFAULT: "#FF0000",
          100: "#FFF1F0",
          200: "#FEECEB",
          700: "#C0362D",
          800: "#C04141",
          900: "#DA0E0F",
          950: "#F04849",
          960: "#EF6969",
          980: "#FC5454",
          failed_page_bg: "#FDEDE8",
          dark: "#F04E42",
          light: "#FEEDEC",
          status: "#DD2B0E",
          light: "#F8B3AA",
        },
        "yellow-bg": "#F7D59B4D",
        yellow: {
          pending_page_bg: "#FDF4DD",
        },
        "profile-sidebar-blue": "#16488F",
        "status-green": "#36AF47",
        "popover-background": "#334264",
        "popover-background-hover": "#2E3B58",
        "status-text-orange": "#E9AA0A",
        "status-blue": "#0585DD",
        "border-light-grey": "#E6E6E6",
        light_blue_bg: "#F8FAFF",
        "light-grey": "#DFDFDF",
        "extra-light-grey": "#F0F2F4",
        "jp-gray": {
          50: "#FAFBFD",
          100: "#F7F8FA",
          200: "#F1F5FA",
          250: "#FDFEFF",
          300: "#E7EAF1",
          400: "#D1D4D8",
          500: "#D8DDE9",
          600: "#CCCFD4",
          700: "#666666",
          800: "#67707D",
          850: "#31333A",
          900: "#333333",
          950: "#202124",
          960: "#2C2D2F",
          970: "#1B1B1D",
          930: "#989AA5",
          940: "#CCD2E2",
          980: "#ACADB8",
          dark_table_border_color: "#2e2f39",
          tabset_gray: "#f6f8f9",
          disabled_border: "#262626",
          table_hover: "#F9FBFF",
          darkgray_background: "#151A1F",
          lightgray_background: "#151A1F",
          text_darktheme: "#F6F8F9",
          lightmode_steelgray: "#CCD2E2",
          tooltip_bg_dark: "#F7F7FA",
          tooltip_bg_light: "#23211D",
          dark_disable_border_color: "#8d8f9a",
          light_table_border_color: "#CDD4EB",
          no_data_border: "#6E727A",
          border_gray: "#354052", // need to check this
          sankey_labels: "#7e828f",
          dark_black: "#0E0E0E",
          banner_black: "#333333",
          light_gray_bg: "#FAFAFA",
          button_gray: "#F7F7F7",
          border_gray: "#E8E8E8", // need to check this
          secondary_hover: "#EEEEEE",
          test_credentials_bg: "#D9D9D959",
          text_muted: "#808080",
        },
        hyperswitch_dark_bg: "#212E46",
        light_blue: "#006DF966",
        light_grey: "#454545",
        hyperswitch_green: "#71B44B",
        light_green: "#32AA52",
        hyperswitch_green_trans: "#71B44B20",
        hyperswitch_red: "#D7625B",
        hyperswitch_background: "#FFFFFF",
        pdf_background: "#F5F5F5",
        offset_white: "#FEFEFE",
        light_white: "#FFFFFF0D",
        unselected_white: "#9197A3",
        brutal_background_color: "#7CFF708A",
        midnight_background_color: "#1A1F36",
        soft_background_color: "#3E3E3E",
        charcoal_background_color: "#FCFEFF",

        /* NEW DESIGN COLORS */
        nd_gray: {
          0: "#FFFFFF",
          25: "#FCFCFD",
          50: "#F5F7FA",
          100: "#FBFBFB",
          150: "#ECEFF3",
          200: "#E1E4EA",
          300: "#CACFD8",
          500: "#606B85",
          400: "#99A0AE",
          600: "#525866",
          700: "#2B303B",
          800: "#222530",
          950: "#0E121B",
        },
        nd_primary_blue: {
          25: "#F6FAFE",
          50: "#E4F1FD",
          100: "#BCD7FA",
          200: "#93BCF6",
          300: "#6AA1F2",
          400: "#4287EF",
          450: "#247DF9",
          500: "#1C6DEA",
          600: "#0561E2",
        },
        //borders gray
        nd_br_gray: {
          150: "#ECEFF3",
          200: "#E1E4EA",
          400: "#E1E1E1",
          500: "#E1E3EA",
        },
        nd_br_red: {
          subtle: "#FCDAD7",
        },
        nd_green: {
          50: "#ECF4EE",
          100: "#E8F8F5",
          150: "#F0FDF4",
          200: "#52B87A",
          300: "#69AF7D",
          400: "#2DA160",
          500: "#11927E",
          600: "#25744C",
        },
        nd_red: {
          50: "#FCF1EF",
          100: "#FDD4CD",
          200: "#FCB5AA",
          400: "#EC5941",
          500: "#DD2B0E",
          600: "#C91C00",
        },
        nd_orange: {
          50: "#FDF1DD",
          100: "#FFE6CC",
          150: "#FFF7ED",
          200: "#FFD6A8",
          300: "#FF6900",
          600: "#9E5400",
        },
        nd_yellow: {
          50: "#FEFCE8",
          100: "#FFFBEE",
          200: "#5E4200",
          300: "#FFDF20",
          500: "#EFB100",
          600: "#D08700",
          700: "#A65F00",
          800: "#998335",
        },
        nd_purple: {
          100: "#FAF5FF",
          200: "#F3E8FF",
          300: "#AD46FF",
          700: "#8200DB",
        },
        nd_pink: {
          100: "#FCE7F3",
          500: "#EC4899",
        },
        nd_teal: {
          100: "#CCFBF1",
          500: "#14B8A6",
        },
      },
      borderRadius: {
        DEFAULT: "var(--borders-default-radius)",
        "10-px": "10px",
        "1.75-rem": "1.75rem",
        "2-rem": "2rem",
      },
      spacing: {
        DEFAULT: "var(--spacing-padding)",
      },
    },
  },
  plugins: [
    plugin(function ({ addUtilities }) {
      const newUtilities = {
        "*::-webkit-scrollbar": {
          display: "none", // chrome and other
        },
        "*": {
          scrollbarWidth: "none", // firefox
        },
        ".show-scrollbar::-webkit-scrollbar": {
          display: "block",
          overflow: "scroll",
          height: "4px",
          width: "8px",
        },
        ".show-scrollbar::-webkit-scrollbar-thumb": {
          display: "block",
          borderRadius: "20rem",
          backgroundColor: "#8A8C8F",
        },
        ".show-scrollbar::-webkit-scrollbar-track": {
          backgroundColor: "#FFFFFFF",
        },
      };
      addUtilities(newUtilities);
    }),
    plugin(function ({ addVariant, addUtilities, e }) {
      addVariant("red", ({ modifySelectors, separator }) => {
        modifySelectors(({ className }) => {
          return `.red${separator}${className}`;
        });
      });
      const newUtilities = {
        ".red .red\\:bg-red": {
          "--tw-bg-opacity": "1",
          "background-color": "rgb(255 0 0 / var(--tw-bg-opacity))",
        },
      };

      addUtilities(newUtilities, ["responsive", "hover"]);
    }),
    plugin(function ({ addUtilities }) {
      const newUtilities = {
        ".primary-gradient-button": {
          boxShadow:
            "0px 0px 0px 1px hsl(from rgb(var(--btn-primary-background-color)) h calc(s + 1) calc(l + 2) / 1)",
          backgroundImage: `linear-gradient(180deg, hsl(from rgb(var(--btn-primary-background-color)) h calc(s + 1) calc(l - 7) / 1) -5%, rgb(var(--btn-primary-background-color)) 107.5%),
            linear-gradient(180deg, hsl(from rgb(var(--btn-primary-background-color)) h calc(s + 2) calc(l + 10) / 1) -6.25%, rgb(var(--btn-primary-background-color)) 100%)`,
          transition: "ease-out 120ms",
          backgroundOrigin: "border-box",
          backgroundClip: "content-box, border-box",
        },
        ".primary-gradient-button:hover": {
          boxShadow:
            "0px 0px 0px 1px hsl(from rgb(var(--btn-primary-hover-background-color)) h calc(s + 1) calc(l + 2) / 1)",
          backgroundImage: `linear-gradient(180deg, rgb(var(--btn-primary-hover-background-color)) 0%, hsl(from rgb(var(--btn-primary-hover-background-color)) h s calc(l + 4) / 1) 100%),
            linear-gradient(180deg, hsl(from rgb(var(--btn-primary-hover-background-color)) h calc(s + 2) calc(l + 10) / 1) -6.25%, rgb(var(--btn-primary-hover-background-color)) 100%)`,
          transition: "ease-out 120ms",
          backgroundOrigin: "border-box",
          backgroundClip: "content-box, border-box",
        },
        ".primary-gradient-button:active": {
          boxShadow: "0px 3px 4px 0px #00000026 inset",
          backgroundImage: `linear-gradient(180deg, hsl(from rgb(var(--btn-primary-background-color)) h calc(s + 1) calc(l - 13) / 1) -5%, rgb(var(--btn-primary-background-color)) 107.5%),
            linear-gradient(180deg, hsl(from rgb(var(--btn-primary-background-color)) calc(h - 1) calc(s + 1) calc(l - 18) / 1) -6.25%, rgb(var(--btn-primary-hover-background-color)) 100%)`,
          transition: "ease-out 120ms",
          backgroundOrigin: "border-box",
          backgroundClip: "content-box, border-box",
        },
        ".primary-gradient-button:focus-visible": {
          boxShadow:
            "0px 0px 0px 3px hsl(from rgb(var(--btn-primary-hover-background-color)) calc(h - 1) calc(s + 3) calc(l + 45) / 1)",
          backgroundImage: `linear-gradient(180deg, hsl(from rgb(var(--btn-primary-background-color)) h calc(s + 1) calc(l - 7) / 1) -5%, rgb(var(--btn-primary-background-color)) 107.5%),
            linear-gradient(180deg, hsl(from rgb(var(--btn-primary-background-color)) h calc(s + 2) calc(l + 10) / 1) -6.25%, rgb(var(--btn-primary-hover-background-color)) 100%)`,
          transition: "ease-out 120ms",
          backgroundOrigin: "border-box",
          backgroundClip: "content-box, border-box",
        },
        ".primary-gradient-button:disabled": {
          boxShadow:
            "0px 0px 0px 1px hsl(from rgb(var(--btn-primary-hover-background-color)) h calc(s + 3) calc(l + 35) / 1)",
          backgroundImage: `linear-gradient(180deg, hsl(from rgb(var(--btn-primary-background-color)) h calc(s - 10) calc(l + 25) / 1) 0%, hsl(from rgb(var(--btn-primary-background-color)) h calc(s - 10) calc(l + 25) / 1) 100%)`,
          backgroundOrigin: "border-box",
          backgroundClip: "content-box, border-box",
        },
        ".secondary-gradient-button": {
          boxShadow: "0px 0px 0px 1px #bfbfc380",
          backgroundImage: `linear-gradient(180deg, rgb(var(--btn-secondary-background-color)) 0%, hsl(from rgb(var(--btn-secondary-background-color)) h s calc(l + 5) / 1) 100%),
            linear-gradient(180deg, hsl(from rgb(var(--btn-secondary-background-color)) h s calc(l + 5) / 1) 0%, hsl(from rgb(var(--btn-secondary-background-color)) h s calc(l + 1) / 1) 97.5%)`,
          transition: "ease-out 120ms",
          backgroundOrigin: "border-box",
          backgroundClip: "content-box, border-box",
        },
        ".secondary-gradient-button:hover": {
          boxShadow: "0px 0px 0px 1px #bfbfc380",
          backgroundImage: `linear-gradient(180deg, rgb(var(--btn-secondary-hover-background-color)) 0%, rgb(var(--btn-secondary-hover-background-color)) 100%),
            linear-gradient(180deg, hsl(from rgb(var(--btn-secondary-background-color)) h s calc(l + 5) / 1) 0%, hsl(from rgb(var(--btn-secondary-hover-background-color)) h calc(s - 11) calc(l - 6) / 0.75) 97.5%)`,
          transition: "ease-out 120ms",
          backgroundOrigin: "border-box",
          backgroundClip: "content-box, border-box",
        },
        ".secondary-gradient-button:active": {
          boxShadow: "0px 3px 4px 0px #0000001a inset",
          backgroundImage: `linear-gradient(180deg, hsl(from rgb(var(--btn-secondary-hover-background-color)) h calc(s - 11) calc(l - 6) / 1) 0%, hsl(from rgb(var(--btn-secondary-background-color)) h s calc(l + 3) / 1) 100%),
            linear-gradient(180deg, hsl(from rgb(var(--btn-secondary-hover-background-color)) h calc(s - 11) calc(l - 6) / 0.75) 0%, hsl(from rgb(var(--btn-secondary-hover-background-color)) h calc(s - 11) calc(l - 6) / 1) 97.5%)`,
          transition: "ease-out 120ms",
          backgroundOrigin: "border-box",
          backgroundClip: "content-box, border-box",
        },
        ".secondary-gradient-button:focus-visible": {
          boxShadow: "0px 0px 0px 3px #bfbfc354",
          backgroundImage: `linear-gradient(180deg, hsl(from rgb(var(--btn-secondary-hover-background-color)) calc(h + 20) calc(s + 23) l / 1) 0%, hsl(from rgb(var(--btn-secondary-hover-background-color)) calc(h + 20) calc(s + 23) l / 1) 100%),
            linear-gradient(180deg, hsl(from rgb(var(--btn-secondary-background-color)) h s calc(l + 3) / 1) 0%, hsl(from rgb(var(--btn-secondary-hover-background-color)) h calc(s - 11) calc(l - 6) / 0.75) 97.5%)`,
          transition: "ease-out 120ms",
          backgroundOrigin: "border-box",
          backgroundClip: "content-box, border-box",
          outline: "none",
        },
        ".secondary-gradient-button:disabled": {
          boxShadow: "0px 0px 0px 1px #bfbfc354",
          backgroundImage: `linear-gradient(180deg, hsl(from rgb(var(--btn-secondary-hover-background-color)) calc(h - 20) calc(s + 10) calc(l - 3) / 1) 0%, hsl(from rgb(var(--btn-secondary-hover-background-color)) calc(h - 20) calc(s + 10) calc(l - 3) / 1) 100%)`,
          backgroundOrigin: "border-box",
          backgroundClip: "content-box, border-box",
        },
      };

      addUtilities(newUtilities, ["responsive", "hover"]);
    }),
  ],
};

const colors = config.theme.extend.colors;
colors.gray = { ...defaultColors.gray };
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
        colorScheme: "dark",
      },
      "html.theme-dark body": {
        backgroundColor: "rgb(var(--colors-background))",
      },
      "html.theme-dark .theme-light-scope": {
        ...lightVariables,
        "--sidebar-secondary": "initial",
        "--sidebar-hover-color": "initial",
        "--sidebar-border-color": "initial",
        "--card-selected-shadow": "initial",
        "--focus-box-shadow": "initial",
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
        darkClassOverrides.map(([className, property, value]) => [
          `html.theme-dark .${className.replace(/[![\]#]/g, "\\$&")}`,
          { [property]: value },
        ]),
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
          boxShadow: "0px 0px 0px 3px #1D3864",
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

module.exports = config;

// clean jp-gray
// refactor colors object
// use Primary and secondary color for button
// we should use UIConfigs value as placeholder in the button
