local SMC_Common_CharacterSkillButtonV2 = {}
SMC_Common_CharacterSkillButtonV2.WidgetPanelList = {
  {
    WidgetName = "UMG_SkillCharacter",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/PC/UIBP_P/CommonSubModule/SubModule_CharactorSkillsUI/SubModule_SkillsButton/UMG_CharacterSkillButton_New.UMG_CharacterSkillButton_New_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_SkillsButton/Controller/c_UMG_CharacterSkillButtonNewV3_PC",
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.CharacterSkillButton
  }
}
SMC_Common_CharacterSkillButtonV2.CommonIconPath = {
  Sprint = "/Game/UI/Common/Atlas/Icon/HUDOperation/icon_submodule_charactor_sprint.icon_submodule_charactor_sprint",
  Execution = "/Game/UI/Common/Atlas/Icon/HUDOperation/icon_submodule_charactor_ultimate.icon_submodule_charactor_ultimate",
  Block = "/Game/UI/Common/Atlas/Icon/HUDOperation/T_HUDOperation_Block.T_HUDOperation_Block"
}
SMC_Common_CharacterSkillButtonV2.FoolProof_PopData = {
  [0] = 1000012181,
  [1] = 1000012179
}
return SMC_Common_CharacterSkillButtonV2
