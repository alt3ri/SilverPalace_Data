local Match3StyleDemoProfileConfig = {
  ProfileId = "StyleDemo",
  GemStyles = {
    ["Gem.Blue"] = {
      Renderer = "UMG",
      Widget = {
        DurationSeconds = 0.2,
        LabelWidgetName = "Text_Label",
        AnimationName = "",
        PoolPrewarm = 16,
        ReferenceSize = {128, 128},
        MaxConcurrent = 128
      }
    },
    ["Gem.Green"] = {
      Renderer = "Material",
      Material = {
        ScalarTracks = {
          {
            Parameter = "GemBrightness",
            DurationSeconds = 0.16,
            Curve = "CubicOut",
            From = 1.4,
            Trigger = "Birth",
            To = 1
          },
          {
            Parameter = "GemBrightness",
            DurationSeconds = 0.12,
            Curve = "SmoothStep",
            From = 1.8,
            Trigger = "Hit",
            To = 1
          },
          {
            Parameter = "GemOpacity",
            DurationSeconds = 0.18,
            Curve = "Linear",
            From = 1,
            Trigger = "Clear",
            To = 0
          }
        },
        Vectors = {
          GemTint = {
            1,
            1,
            1,
            1
          }
        },
        VectorTracks = {
          {
            Parameter = "GemTint",
            DurationSeconds = 0.12,
            Curve = "SmoothStep",
            From = {
              1,
              1,
              1,
              1
            },
            Trigger = "Hit",
            To = {
              0.8,
              0.9,
              1,
              1
            }
          }
        },
        Scalars = {GemOpacity = 1, GemBrightness = 1}
      }
    }
  }
}
return Match3StyleDemoProfileConfig
