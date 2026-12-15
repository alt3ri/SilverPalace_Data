local SM_DT_DungeonTestUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_DT_DungeonTestUI.SubModuleConfig = _SP.MakeClass("Module/MainModule_DungeonTest/SM_DT_DungeonTestUI/SMC_DT_DungeonTestUI"):New()
SM_DT_DungeonTestUI.SystemListConfig = _SP.MakeClass("Module/MainModule_DungeonTest/SM_DT_DungeonTestUI/SL_DT_DungeonTestUI"):New()

function SM_DT_DungeonTestUI:OnConstruct(MainModuleConfig)
end

function SM_DT_DungeonTestUI:OnInitialize(MainModuleConfig)
  self.FlowControllerModule = self:GetOtherSubModule("FlowController")
end

function SM_DT_DungeonTestUI:OnSubModuleActive(WaitingList)
end

function SM_DT_DungeonTestUI:OnUnInitialize()
end

return SM_DT_DungeonTestUI
