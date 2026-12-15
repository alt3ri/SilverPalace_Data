local Copy = require("Module/CommonSubModule/SubModule_QAGM/QAGMSupport").Copy
local Style = {}
Style.Default = {
  NameFontSize = 28,
  DescriptionFontSize = 22,
  ActionFontSize = 23,
  TriggerFontSize = 28,
  CardMinHeight = 224,
  BodyPadding = {
    left = 24,
    right = 24,
    top = 20,
    bottom = 20
  },
  Text = {
    R = 0.94,
    G = 0.96,
    B = 0.99,
    A = 1
  },
  MutedText = {
    R = 0.64,
    G = 0.69,
    B = 0.76,
    A = 1
  },
  CardSurface = {
    R = 0.016,
    G = 0.018,
    B = 0.023,
    A = 0.94
  },
  MainButtonColors = {
    normal = {
      R = 1,
      G = 1,
      B = 1,
      A = 0
    },
    hovered = {
      R = 1,
      G = 1,
      B = 1,
      A = 0.035
    },
    pressed = {
      R = 0.2,
      G = 0.45,
      B = 0.8,
      A = 0.08
    },
    disabled = {
      R = 0,
      G = 0,
      B = 0,
      A = 0
    }
  },
  ActionButtonColors = {
    normal = {
      R = 0.07,
      G = 0.11,
      B = 0.17,
      A = 0.98
    },
    hovered = {
      R = 0.12,
      G = 0.19,
      B = 0.28,
      A = 1
    },
    pressed = {
      R = 0.04,
      G = 0.07,
      B = 0.12,
      A = 1
    },
    disabled = {
      R = 0.02,
      G = 0.023,
      B = 0.028,
      A = 0.65
    }
  },
  ParameterButtonColors = {
    normal = {
      R = 0.03,
      G = 0.28,
      B = 0.62,
      A = 1
    },
    hovered = {
      R = 0.04,
      G = 0.4,
      B = 0.84,
      A = 1
    },
    pressed = {
      R = 0.02,
      G = 0.16,
      B = 0.42,
      A = 1
    },
    disabled = {
      R = 0.02,
      G = 0.028,
      B = 0.04,
      A = 0.65
    }
  }
}

function Style.Resolve(overrides)
  local result = Copy(Style.Default)
  for key, value in pairs(overrides or {}) do
    result[key] = Copy(value)
  end
  return result
end

return Style
