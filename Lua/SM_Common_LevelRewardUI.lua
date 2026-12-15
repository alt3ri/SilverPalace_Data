local SM_Common_LevelRewardUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_LevelRewardUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_LevelRewardUI/SMC_Common_LevelRewardUI"):New()
SM_Common_LevelRewardUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_LevelRewardUI/SL_Common_LevelRewardUI"):New()

function SM_Common_LevelRewardUI:OnConstruct(MainModuleConfig)
end

function SM_Common_LevelRewardUI:OnInitialize(MainModuleConfig)
  self._handleProxy = self:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.LevelRewardUI,
    WidgetName = "UMG_LevelReward_Main"
  })
end

function SM_Common_LevelRewardUI:TryExitSystem()
  if self._handleProxy then
    self._handleProxy:TryExitSystem()
    self._handleProxy = nil
  end
end

function SM_Common_LevelRewardUI:OnUnInitialize()
end

function SM_Common_LevelRewardUI:GetLevelRewardUISystem()
  return self:GetSubModuleSystem("LevelRewardUI")
end

function SM_Common_LevelRewardUI:GetAllLevelRewardData()
  return self:GetLevelRewardUISystem():GetAllLevelRewardData()
end

function SM_Common_LevelRewardUI:GM_PrintAllLevelRewardUIData()
  self:GetLevelRewardUISystem():GM_PrintAllLevelRewardUIData()
end

function SM_Common_LevelRewardUI:OnSystemFunctionActive(Params, SystemFunctionType)
  self:OpenWidget("UMG_LevelReward_Main")
end

return SM_Common_LevelRewardUI
