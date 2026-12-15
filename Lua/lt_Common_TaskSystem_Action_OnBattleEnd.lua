local lt_Common_TaskSystem_Action_OnBattleEnd = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

local function GetWEE()
  return _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
end

function lt_Common_TaskSystem_Action_OnBattleEnd:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_OnBattleEnd:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_OnBattleEnd:StartAction_CallFromBase(...)
  self.Released = false
  self.EndedHandle = nil
  local WEE = GetWEE()
  if nil == WEE then
    self:LevelActionLog("LA-OnBattleEnd:StartAction WEE nil, should only be used in BigWorld")
    return
  end
  if not WEE:IsInBattle() then
    self:LevelActionLog("LA-OnBattleEnd:StartAction not in battle, which shouldn't happen")
  end
  self.EndedHandle = WEE:RegisterOnWorldBattleEnded(self, self.OnBattleFieldEnd)
  self:LevelActionLog("LA-OnBattleEnd:StartAction listening OnWorldBattleEnded")
end

function lt_Common_TaskSystem_Action_OnBattleEnd:OnBattleFieldEnd(BattleType, BattleResult)
  if BattleResult ~= _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_SUCCESS then
    self:LevelActionLog("LA-OnBattleEnd:End result=%s != SUCCESS, keep waiting", tostring(BattleResult))
    return
  end
  self:Release("battle ended success")
end

function lt_Common_TaskSystem_Action_OnBattleEnd:Release(reason)
  if self.Released then
    return
  end
  self.Released = true
  self:LevelActionLog("LA-OnBattleEnd:Release reason=%s -> OnActionEnd_Base", tostring(reason))
  self:OnActionEnd_Base()
end

function lt_Common_TaskSystem_Action_OnBattleEnd:CleanupHandles()
  local WEE = GetWEE()
  if WEE and self.EndedHandle then
    WEE:UnRegisterOnWorldBattleEnded(self.EndedHandle)
    self.EndedHandle = nil
  end
end

function lt_Common_TaskSystem_Action_OnBattleEnd:OnUnInitialize_CallFromBase()
  self:CleanupHandles()
  self.Released = true
end

return lt_Common_TaskSystem_Action_OnBattleEnd
