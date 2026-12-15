local SM_Common_TrainCarBattleUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_TrainCarBattleUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_TrainCarBattleUI/SMC_Common_TrainCarBattleUI"):New()
SM_Common_TrainCarBattleUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_TrainCarBattleUI/SL_Common_TrainCarBattleUI"):New()

function SM_Common_TrainCarBattleUI:OnInitialize(MainModuleConfig)
  self.CrosshairProxyHandle = self:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.TrainCarBattleUI_Crosshair,
    WidgetName = "UMG_TrainCarBattle_Crosshair"
  })
  self.MagazineProxyHandle = self:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.TrainCarBattleUI_Magazine,
    WidgetName = "UMG_TrainCarBattle_Magazine"
  })
  self.OperationTipProxyHandle = self:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.TrainCarBattleUI_OperationTip,
    WidgetName = "UMG_TrainCarBattle_OperationTip"
  })
end

function SM_Common_TrainCarBattleUI:OnUnInitialize()
end

return SM_Common_TrainCarBattleUI
