local SMC_Common_CharacterSkillButton = {}
SMC_Common_CharacterSkillButton.WidgetPanelList = {
  {
    WidgetName = "UMG_SkillCharacter",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/PC/UIBP_P/CommonSubModule/SubModule_CharactorSkillsUI/SubModule_SkillsButton/UMG_CharacterSkillButton_New.UMG_CharacterSkillButton_New_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CharactorSkillsUI/SubModule_SkillsButton/Controller/c_UMG_CharacterSkillButtonNew_PC"
  }
}
SMC_Common_CharacterSkillButton.CommonIconPath = {
  Sprint = "/Game/UI/Common/Atlas/Icon/HUDOperation/icon_submodule_charactor_sprint.icon_submodule_charactor_sprint",
  Execution = "/Game/UI/Common/Atlas/Icon/HUDOperation/icon_submodule_charactor_ultimate.icon_submodule_charactor_ultimate",
  Block = "/Game/UI/Common/Atlas/Icon/HUDOperation/icon_submodule_focusbutton_horse_elegant.icon_submodule_focusbutton_horse_elegant"
}
SMC_Common_CharacterSkillButton.FoolProof_PopData = {
  [0] = 1000012181,
  [1] = 1000012179
}
return SMC_Common_CharacterSkillButton
