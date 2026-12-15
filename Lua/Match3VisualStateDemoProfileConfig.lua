local Match3VisualStateDemoProfileConfig = {
  Resources = {
    ["Match3.State.HoverTint"] = {
      Path = "/Game/UI/Common/UIBP_P/MainModule_UnitTest/SM_UT_Match3GameTest/CC_Match3GameTest_HoverTint.CC_Match3GameTest_HoverTint",
      Type = "CurveLinearColor"
    },
    ["Match3.State.LockedOpacity"] = {
      Path = "/Game/UI/Common/UIBP_P/MainModule_UnitTest/SM_UT_Match3GameTest/CF_Match3GameTest_LockedOpacity.CF_Match3GameTest_LockedOpacity",
      Type = "CurveFloat"
    },
    ["Match3.State.HoverScale"] = {
      Path = "/Game/UI/Common/UIBP_P/MainModule_UnitTest/SM_UT_Match3GameTest/CV_Match3GameTest_HoverScale.CV_Match3GameTest_HoverScale",
      Type = "CurveVector"
    },
    ["Match3.State.CellRing"] = {
      Path = "/Game/UI/Common/UIBP_P/MainModule_UnitTest/SM_UT_Match3GameTest/UMG_Match3GameTest_StateRing.UMG_Match3GameTest_StateRing_C",
      Type = "Widget"
    }
  },
  VisualStates = {
    CellHovered = {
      Decoration = {
        MaxConcurrent = 8,
        AnimationName = "Anim_State",
        PoolPrewarm = 4,
        SizeCells = {1.02, 1.02},
        ReferenceSize = {128, 128},
        WidgetResourceId = "Match3.State.CellRing"
      }
    },
    Locked = {},
    Hovered = {}
  },
  ProfileId = "VisualStateDemo",
  GemStyles = {
    ["Gem.Blue"] = {
      Widget = {
        DurationSeconds = 0.2,
        LabelWidgetName = "Text_Label",
        AnimationName = "",
        PoolPrewarm = 8,
        ReferenceSize = {128, 128},
        MaxConcurrent = 128
      },
      Renderer = "UMG",
      StateAnimations = {
        Hinted = "Anim_Hint",
        Selected = "Anim_Selected",
        Locked = "Anim_Locked",
        Pressed = "Anim_Pressed",
        Hovered = "Anim_Hover"
      }
    },
    ["Gem.Green"] = {
      Renderer = "Material",
      Material = {
        Vectors = {
          GemTint = {
            1,
            1,
            1,
            1
          }
        },
        Scalars = {GemOpacity = 1, GemBrightness = 1}
      }
    }
  }
}
return Match3VisualStateDemoProfileConfig
