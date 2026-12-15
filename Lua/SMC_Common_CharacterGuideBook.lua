local SMC_Common_CharacterGuideBook = {}
SMC_Common_CharacterGuideBook.TabIndex = {
  Material = 1,
  Motive = 2,
  Equipment = 3,
  Team = 4
}
SMC_Common_CharacterGuideBook.CharacterGuideBookMaterialGroupText = {
  [_SP.DataManager.DataEnumTypeConfig.CharacterGuideBookMaterialGroup.Common] = 1010900162,
  [_SP.DataManager.DataEnumTypeConfig.CharacterGuideBookMaterialGroup.Level] = 1010900163,
  [_SP.DataManager.DataEnumTypeConfig.CharacterGuideBookMaterialGroup.Talent] = 1010900164
}
SMC_Common_CharacterGuideBook.TabDataList = {
  {
    EnumType = SMC_Common_CharacterGuideBook.TabIndex.Material,
    Title = "\229\133\187\230\136\144\230\157\144\230\150\153"
  },
  {
    EnumType = SMC_Common_CharacterGuideBook.TabIndex.Motive,
    Title = "\229\138\168\230\156\186\229\133\187\230\136\144"
  },
  {
    EnumType = SMC_Common_CharacterGuideBook.TabIndex.Equipment,
    Title = "\232\163\133\229\164\135\229\133\187\230\136\144"
  },
  {
    EnumType = SMC_Common_CharacterGuideBook.TabIndex.Team,
    Title = "\233\152\159\228\188\141\229\133\187\230\136\144"
  }
}
SMC_Common_CharacterGuideBook.HeadBgIcons = {
  [_SP.DataManager.DataEnumTypeConfig.ItemRare.Gold] = "/Game/UI/Common/Atlas/Sprites/Common/HeadList/img_common_headlist_quality_01.img_common_headlist_quality_01",
  [_SP.DataManager.DataEnumTypeConfig.ItemRare.Purple] = "/Game/UI/Common/Atlas/Sprites/Common/HeadList/img_common_headlist_quality_02.img_common_headlist_quality_02",
  [_SP.DataManager.DataEnumTypeConfig.ItemRare.Blue] = "/Game/UI/Common/Atlas/Sprites/Common/HeadList/img_common_headlist_quality_03.img_common_headlist_quality_03",
  [_SP.DataManager.DataEnumTypeConfig.ItemRare.Green] = "/Game/UI/Common/Atlas/Sprites/Common/HeadList/img_common_headlist_quality_03.img_common_headlist_quality_03",
  [_SP.DataManager.DataEnumTypeConfig.ItemRare.White] = "/Game/UI/Common/Atlas/Sprites/Common/HeadList/img_common_headlist_quality_03.img_common_headlist_quality_03"
}
SMC_Common_CharacterGuideBook.TabSystemFunctionType = {
  [SMC_Common_CharacterGuideBook.TabIndex.Material] = _SP.SystemFunctionController.Config.SystemFunctionType.CharacterTalentSkill,
  [SMC_Common_CharacterGuideBook.TabIndex.Motive] = _SP.SystemFunctionController.Config.SystemFunctionType.CharacterMotive,
  [SMC_Common_CharacterGuideBook.TabIndex.Equipment] = _SP.SystemFunctionController.Config.SystemFunctionType.CharacterEquipment,
  [SMC_Common_CharacterGuideBook.TabIndex.Team] = false
}
SMC_Common_CharacterGuideBook.WidgetPanelList = {
  {
    WidgetName = "UMG_CharacterGuideBook",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_DetectiveGuideUI/CharacterGuideBook/UMG_CharacterGuideBook.UMG_CharacterGuideBook_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterGuideBook/Controller/c_UMG_CharacterGuideBook",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.CharacterGuideBook,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
SMC_Common_CharacterGuideBook.DynamicWidgetList = {
  {
    ControllerName = "UMG_DetectiveGuideUI_CharacterGuideBook_Mission_Item2",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_DetectiveGuideUI/CharacterGuideBook/UMG_DetectiveGuideUI_CharacterGuideBook_Mission_Item2.UMG_DetectiveGuideUI_CharacterGuideBook_Mission_Item2_C",
    LuaFile = "Module/CommonSubModule/SubModule_CharacterGuideBook/Controller/c_UMG_DetectiveGuideUI_CharacterGuideBook_Mission_Item2"
  }
}
return SMC_Common_CharacterGuideBook
