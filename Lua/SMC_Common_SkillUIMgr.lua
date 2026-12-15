local SMC_Common_SkillUIMgr = {}
SMC_Common_SkillUIMgr.WidgetPanelList = {}
SMC_Common_SkillUIMgr.bBindingDebug = true
SMC_Common_SkillUIMgr.UE_BASE = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterSkillsUI/"
SMC_Common_SkillUIMgr.LUA_BASE = "Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Characters/SkillsUI_%s/Controller/"
SMC_Common_SkillUIMgr.FrameCurvePath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterSkillsUI/Grimm/FrameScaleCurve.FrameScaleCurve"
SMC_Common_SkillUIMgr.VXScaleCurvePath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterSkillsUI/Grimm/VXScaleCurve.VXScaleCurve"
SMC_Common_SkillUIMgr.PointState = {
  Empty = 0,
  Ready = 1,
  Full = 2
}
return SMC_Common_SkillUIMgr
