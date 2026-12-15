local s_CSM_GUT_GMSubsytem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GUT_GMSubsytem:OnConstruct(waitingList)
  self.GM_Category = "GuideUnitTest"
end

function s_CSM_GUT_GMSubsytem:OnInitialize(waitingList)
  self:GMAddDebugPanel()
end

function s_CSM_GUT_GMSubsytem:OnUnInitialize()
end

function s_CSM_GUT_GMSubsytem:GMAddDebugPanel()
  local jump_one_str = "\232\183\179\232\191\135\229\189\147\229\137\141\230\173\165\233\170\164"
  local jump_all_str = "\232\183\179\232\191\135\230\137\128\230\156\137\230\173\165\233\170\164"
  local start_guide_str = "\230\183\187\229\138\160\229\141\149\230\173\165\229\188\149\229\175\188"
  local start_task_guide_str = "\229\188\128\229\167\139\228\187\187\229\138\161\229\188\149\229\175\188(\229\141\149\230\173\165)"
  local start_task_guide_str = "\229\188\128\229\167\139\228\187\187\229\138\161\229\188\149\229\175\188"
  local dummy_currency_data = "\230\183\187\229\138\160\232\180\167\229\184\129_GUT(\231\186\175\230\156\172\229\156\176)"
  local open_shopui_str = "\230\137\147\229\188\128\229\149\134\229\159\142\231\149\140\233\157\162_GUT"
end

function s_CSM_GUT_GMSubsytem:StartGuide_GUT(Param1, _)
  local guide_id_arr = _SP.SPUtil.split(Param1, ",")
  for _, guide_id in ipairs(guide_id_arr) do
    _SP.ModuleManager.CurrentModule.SubModules.DataDriver:StartGuide(guide_id)
  end
end

function s_CSM_GUT_GMSubsytem:JumpOne_GUT(_)
  self:GetOtherSubModule("DataDriver"):StopGuide()
end

function s_CSM_GUT_GMSubsytem:JumpAll_GUT(_)
  self:GetOtherSubModule("DataDriver"):StopAllGuide()
end

function s_CSM_GUT_GMSubsytem:StartTaskGuideOneStep_GUT(Param1, _)
  local guide_id = tonumber(Param1)
  _SP.ModuleManager.CurrentModule.SubModules.DataDriver:StartTaskGuide(guide_id, true)
end

function s_CSM_GUT_GMSubsytem:StartTaskGuide_GUT(Param1, _)
  local guide_id = tonumber(Param1)
  _SP.ModuleManager.CurrentModule.SubModules.DataDriver:StartTaskGuide(guide_id)
end

function s_CSM_GUT_GMSubsytem:FakeShopData_GUT(Params1)
  local ShopID = tonumber(Params1)
  local FakeDataModule = _SP.ModuleManager.CurrentModule.SubModules.FakeDataManager
  if not FakeDataModule then
    return
  end
  FakeDataModule:BuildShopFakeData(ShopID)
end

function s_CSM_GUT_GMSubsytem:FakeMoneyData_GUT(Params1, Params2)
  local MoneyType = Params1 and tonumber(Params1) or 1
  local Number = Params2 and tonumber(Params2) or 100000
  local FakeDataModule = _SP.ModuleManager.CurrentModule.SubModules.FakeDataManager
  if not FakeDataModule then
    return
  end
  FakeDataModule:BuildMoneyFakeData(MoneyType, Number)
end

function s_CSM_GUT_GMSubsytem:OpenSystemFunc_GUT(Param1, _)
  local SystemFuncGroupName = Param1[1]
  local SFC = _SP.SystemFunctionController
  local SFC_Config = SFC.Config
  if not SFC then
    _SP.Logger.LogError("GMSystem:OpenSystemFunc_Guide_UnitTest - SystemFunctionController not found")
    return
  end
  local FuncConfig = SFC_Config.SystemFunctionGroupConfig[SystemFuncGroupName]
  if not FuncConfig then
    _SP.Logger.LogError("GMSystem:OpenSystemFunc_Guide_UnitTest - SystemFunctionGroupConfig not found for " .. SystemFuncGroupName)
    return
  end
  if FuncConfig.Category == SFC_Config.GroupCategory.Mutex then
    _SP.SystemFunctionController:SwitchMutexGroup(SystemFuncGroupName, _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Normal", {}, false)
  elseif FuncConfig.Category == SFC_Config.GroupCategory.Background then
    _SP.SystemFunctionController:SwitchBackgroundGroup(SystemFuncGroupName, _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Normal", {}, false)
  elseif FuncConfig.Category == SFC_Config.GroupCategory.Floating then
    _SP.SystemFunctionController:SwitchFloatingGroup(SystemFuncGroupName, _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Normal", {}, false)
  else
    _SP.SystemFunctionController:SwitchDependentGroup(SystemFuncGroupName, _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Normal", {}, false)
  end
end

return s_CSM_GUT_GMSubsytem
