local lt_Common_TaskSystem_Action_OnBattleFailed = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

local function GetWEE()
  return _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
end

function lt_Common_TaskSystem_Action_OnBattleFailed:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_OnBattleFailed:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_OnBattleFailed:StartAction_CallFromBase(...)
  self.Released = false
  self.PendingRelease = false
  self.FinishedHandle = nil
  self.EndedHandle = nil
  local WEE = GetWEE()
  if nil == WEE then
    self:LevelActionLog("LA-OnBattleFailed:StartAction WEE nil, should only be used in BigWorld")
    return
  end
  if not WEE:IsInBattle() then
    self:LevelActionLog("LA-OnBattleFailed:StartAction not in battle, which shouldn't happen")
  end
  self.FinishedHandle = WEE:RegisterOnWorldBattleFinished(self, self.OnBattleFieldFinish)
  self.EndedHandle = WEE:RegisterOnWorldBattleEnded(self, self.OnWorldBattleEnded)
  self:LevelActionLog("LA-OnBattleFailed:StartAction listening OnWorldBattleFinished + OnWorldBattleEnded")
end

function lt_Common_TaskSystem_Action_OnBattleFailed:OnBattleFieldFinish(BattleType, BattleResult)
  if BattleResult == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_SUCCESS then
    self:LevelActionLog("LA-OnBattleFailed:Finish result=SUCCESS, keep waiting for failure")
    return
  end
  self.PendingRelease = true
  self:LevelActionLog("LA-OnBattleFailed:Finish result=%s, mark PendingRelease, defer release to WEE End", tostring(BattleResult))
end

function lt_Common_TaskSystem_Action_OnBattleFailed:OnWorldBattleEnded(BattleType, BattleResult)
  if not self.PendingRelease then
    return
  end
  self:Release("WEE End after Finish-fail")
end

function lt_Common_TaskSystem_Action_OnBattleFailed:Release(reason)
  if self.Released then
    return
  end
  self.Released = true
  self:LevelActionLog("LA-OnBattleFailed:Release reason=%s -> OnActionEnd_Base", tostring(reason))
  self:OnActionEnd_Base()
end

function lt_Common_TaskSystem_Action_OnBattleFailed:CleanupHandles()
  local WEE = GetWEE()
  if WEE then
    if self.FinishedHandle then
      WEE:UnRegisterOnWorldBattleFinished(self.FinishedHandle)
      self.FinishedHandle = nil
    end
    if self.EndedHandle then
      WEE:UnRegisterOnWorldBattleEnded(self.EndedHandle)
      self.EndedHandle = nil
    end
  end
end

function lt_Common_TaskSystem_Action_OnBattleFailed:OnUnInitialize_CallFromBase()
  if self.PendingRelease and not self.Released then
    self.Released = true
    self:OnActionEnd_Base()
  end
  self:CleanupHandles()
end

return lt_Common_TaskSystem_Action_OnBattleFailed
