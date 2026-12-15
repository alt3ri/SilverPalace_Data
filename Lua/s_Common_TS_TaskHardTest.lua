local s_Common_TS_TaskHardTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local TaskHardTestActionID = 100019200
local TaskHardTestTargetMapID = 520001001001

function s_Common_TS_TaskHardTest:OnInitialize()
  self.bTravelToTargetMap = false
  self.TaskInfoSystem = self:GetSubModuleOtherSystem("TaskInfoSystem")
  if self.TaskInfoSystem == nil then
    _SP.Logger.LogError("TaskHardTest: TaskInfoSystem is nil during initialize")
    return
  end
  local Authentic = _SP.VersionUpdateManager.Authentic
  if not _SP.CPPUtil.IsEarlyAccess() and Authentic:IsInAudit() then
    self.ActionSettlementHandle = self.TaskInfoSystem.MultiCastDelegate_OnActionSettlement:Register(self, self.OnActionSettlement)
    _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskHardTest:OnInitialize InAudit, TestActionID: %s, MapID: %s", tostring(TaskHardTestActionID), tostring(TaskHardTestTargetMapID))
  end
end

function s_Common_TS_TaskHardTest:OnUnInitialize()
  if self.TaskInfoSystem ~= nil and nil ~= self.ActionSettlementHandle then
    self.TaskInfoSystem.MultiCastDelegate_OnActionSettlement:UnRegister(self.ActionSettlementHandle)
  end
  self.ActionSettlementHandle = nil
end

function s_Common_TS_TaskHardTest:OnActionSettlement(TaskType, ActionID)
  if ActionID ~= TaskHardTestActionID then
    return
  end
  local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if nil == WorldRegionModule then
    _SP.Logger.LogWarn("s_Common_TS_TaskHardTest:OnActionSettlement WorldRegionModule is nil; cannot travel to target map")
    return
  end
  WorldRegionModule:TravelToMap(TaskHardTestTargetMapID)
  self.bTravelToTargetMap = true
  _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskHardTest:OnActionSettlement ActionID matched, Travel to target map, TestActionID: %s, MapID: %s", tostring(TaskHardTestActionID), tostring(TaskHardTestTargetMapID))
end

return s_Common_TS_TaskHardTest
