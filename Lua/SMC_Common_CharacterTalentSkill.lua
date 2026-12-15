local SMC_Common_CharacterTalentSkill = {}
SMC_Common_CharacterTalentSkill.NodeLayout = {
  [1] = {
    [1] = {
      SkillNode = 1,
      AttributeNodes = {
        -1,
        11,
        6
      }
    },
    [2] = {
      SkillNode = 2,
      AttributeNodes = {
        16,
        12,
        7
      }
    },
    [3] = {
      SkillNode = 3,
      AttributeNodes = {
        -1,
        13,
        8
      }
    },
    [4] = {
      SkillNode = 4,
      AttributeNodes = {
        17,
        14,
        9
      }
    },
    [5] = {
      SkillNode = 5,
      AttributeNodes = {
        -1,
        15,
        10
      }
    }
  }
}
SMC_Common_CharacterTalentSkill.UpgradeUITab = {
  [1] = {Title = 1010900107},
  [2] = {Title = 1010900108}
}
SMC_Common_CharacterTalentSkill.WidgetPanelList = {
  {
    WidgetName = "UMG_CharacterTalent",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterTalentSkill/UMG_CharacterTalent.UMG_CharacterTalent_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterTalentSkill/Controller/c_UMG_CharacterTalent"
  },
  {
    WidgetName = "UMG_CharacterTalent_UpgradeUI",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterTalentSkill/UMG_CharacterTalent_UpgradeUI.UMG_CharacterTalent_UpgradeUI_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterTalentSkill/Controller/c_UMG_CharacterTalent_UpgradeUI",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bExclusiveInput = true
  },
  {
    WidgetName = "UMG_CharacterTalent_Preview",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterTalentSkill/UMG_CharacterTalent_Preview.UMG_CharacterTalent_Preview_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterTalentSkill/Controller/c_UMG_CharacterTalent_Preview",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_CharacterTalent_Popup_Activate",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerTop,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterTalentSkill/UMG_CharacterTalent_Popup_Activate.UMG_CharacterTalent_Popup_Activate_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterTalentSkill/Controller/c_UMG_CharacterTalent_Popup_Activate",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_CharacterTalent_Popup_Upgrade",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerTop,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterTalentSkill/UMG_CharacterTalent_Popup_Upgrade.UMG_CharacterTalent_Popup_Upgrade_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterTalentSkill/Controller/c_UMG_CharacterTalent_Popup_Upgrade",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
return SMC_Common_CharacterTalentSkill
