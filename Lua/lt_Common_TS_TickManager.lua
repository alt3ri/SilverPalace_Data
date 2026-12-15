local lt_Common_TS_TickManager = {}

function lt_Common_TS_TickManager:OnConstruct()
  self.IsTicking = false
  self.RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
  self.DLink_TickObj_LvA = _SP.DeclarationUtil.LuaDoublyLinkedList()
  self.DLink_TickObj_LvB = _SP.DeclarationUtil.LuaDoublyLinkedList()
  self.DLink_TickObj_Range = _SP.DeclarationUtil.LuaDoublyLinkedList()
  self.RangeMgr = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/ModuleSystem/lt_Common_TS_RangeMgr"):New()
  self.NearIDMap = {}
end

function lt_Common_TS_TickManager:StartTicking()
  if self.RoleManagerModule == nil then
    self.RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
  end
  self.IsTicking = true
end

function lt_Common_TS_TickManager:StopTicking()
  self.IsTicking = false
end

function lt_Common_TS_TickManager:RegisterTickObjectLvA(Target)
  if not Target or self.DLink_TickObj_LvA:get(Target.ParentAction.ActionID) then
    _SP.Logger.LogWithGFrameNumber("lt_Common_TS_TickManager:RegisterTickObject Target is nil or already registered")
    return
  end
  _SP.Logger.LogWithGFrameNumber("lt_Common_TS_TickManager:RegisterTickObject ActionID : %s", tostring(Target.ParentAction.ActionID))
  self.DLink_TickObj_LvA:add(Target.ParentAction.ActionID, Target)
end

function lt_Common_TS_TickManager:UnRegisterTickObjectLvA(Target)
  if not Target then
    return
  end
  _SP.Logger.LogWithGFrameNumber("lt_Common_TS_TickManager:UnRegisterTickObject ActionID : %s", tostring(Target.ParentAction.ActionID))
  self.DLink_TickObj_LvA:remove(Target.ParentAction.ActionID)
end

function lt_Common_TS_TickManager:RegisterTickObject(Target)
  if not Target or self.DLink_TickObj_LvB:get(Target.ParentAction.ActionID) then
    _SP.Logger.LogWithGFrameNumber("lt_Common_TS_TickManager:RegisterTickObject Target is nil or already registered")
    return
  end
  _SP.Logger.LogWithGFrameNumber("lt_Common_TS_TickManager:RegisterTickObject ActionID : %s", tostring(Target.ParentAction.ActionID))
  self.DLink_TickObj_LvB:add(Target.ParentAction.ActionID, Target)
end

function lt_Common_TS_TickManager:UnRegisterTickObject(Target)
  if not Target then
    return
  end
  _SP.Logger.LogWithGFrameNumber("lt_Common_TS_TickManager:UnRegisterTickObject ActionID : %s", tostring(Target.ParentAction.ActionID))
  self.DLink_TickObj_LvB:remove(Target.ParentAction.ActionID)
end

function lt_Common_TS_TickManager:RegisterRangeTick(Target, X, Y, Z, Radius)
  if not Target or not Target.ParentAction then
    _SP.Logger.LogWithGFrameNumber("lt_Common_TS_TickManager:RegisterRangeTick Target is nil or ParentAction is nil")
    return
  end
  local ID = Target.ParentAction.ActionID
  self.DLink_TickObj_Range:add(ID, Target)
  self.RangeMgr:AddRangeByRadius(ID, X, Y, Z, Radius)
  _SP.Logger.LogWithGFrameNumber("lt_Common_TS_TickManager:RegisterRangeTick ActionID : %s", tostring(ID))
end

function lt_Common_TS_TickManager:UnRegisterRangeTick(Target)
  if not Target or not Target.ParentAction then
    return
  end
  local ID = Target.ParentAction.ActionID
  self.DLink_TickObj_Range:remove(ID)
  self.RangeMgr:RemoveRange(ID)
  self:UnRegisterTickObject(Target)
  _SP.Logger.LogWithGFrameNumber("lt_Common_TS_TickManager:UnRegisterRangeTick ActionID : %s", tostring(ID))
end

function lt_Common_TS_TickManager:CheckTickCond_LvB()
  if self.RoleManagerModule == nil then
    return true
  end
  local roleOutState = self.RoleManagerModule:GetRoleOuterState()
  if roleOutState == UE.ESPRoleState.Battle then
    return false
  end
  return true
end

function lt_Common_TS_TickManager:OnTick(DeltaTime)
  if not self.IsTicking then
    return
  end
  for _, laObj in pairs(self.DLink_TickObj_LvA) do
    if laObj and laObj.OnCoreTick_ActionBase then
      laObj:OnCoreTick_ActionBase(DeltaTime)
    end
  end
  if self:CheckTickCond_LvB() then
    for _, laObj in pairs(self.DLink_TickObj_LvB) do
      if laObj and laObj.OnCoreTick_ActionBase then
        laObj:OnCoreTick_ActionBase(DeltaTime)
      end
    end
    if self.DLink_TickObj_Range:count() > 0 and self.RoleManagerModule ~= nil then
      local X, Y, Z = self.RoleManagerModule:GetCharacterLocation()
      if nil ~= X and nil ~= Y and nil ~= Z then
        _SP.SPUtil.ResetTable(self.NearIDMap)
        self.RangeMgr:QueryNearIDList(X, Y, Z, self.NearIDMap)
        for ID in pairs(self.NearIDMap) do
          local Target = self.DLink_TickObj_Range:get(ID)
          if Target and Target.OnCoreTick_ActionBase then
            Target:OnCoreTick_ActionBase(DeltaTime)
          end
        end
      end
    end
  end
end

function lt_Common_TS_TickManager:DebugLogTick()
  _SP.Logger.LogWithGFrameNumber("lt_Common_TS_TickManager:DebugLogTick LvACnt: %d, LvBCnt: %d", self.DLink_TickObj_LvA:count(), self.DLink_TickObj_LvB:count())
  local TotalRangeCnt = self.DLink_TickObj_Range:count()
  local NearRangeCnt = 0
  local NearRangeIDList = {}
  local X, Y, Z
  if self.RoleManagerModule ~= nil then
    X, Y, Z = self.RoleManagerModule:GetCharacterLocation()
  end
  _SP.SPUtil.ResetTable(self.NearIDMap)
  if nil ~= X and nil ~= Y and nil ~= Z then
    self.RangeMgr:QueryNearIDList(X, Y, Z, self.NearIDMap)
    for ID in pairs(self.NearIDMap) do
      NearRangeCnt = NearRangeCnt + 1
      NearRangeIDList[#NearRangeIDList + 1] = ID
    end
  end
  table.sort(NearRangeIDList)
  _SP.Logger.LogWithGFrameNumber("lt_Common_TS_TickManager:DebugLogTick RangeTotalCnt: %d, NearRangeCnt: %d", TotalRangeCnt, NearRangeCnt)
  _SP.Logger.LogWithGFrameNumber("lt_Common_TS_TickManager:DebugLogTick NearRangeIDList: %s", table.concat(NearRangeIDList, ","))
end

return lt_Common_TS_TickManager
