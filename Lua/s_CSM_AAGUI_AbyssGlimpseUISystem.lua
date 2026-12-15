local s_CSM_AAGUI_AbyssGlimpseUISystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local PLACEHOLDER_PROGRESS = -1

function s_CSM_AAGUI_AbyssGlimpseUISystem:OnConstruct(WaitingList)
  self._ActivityID = 0
  self._HandleProxy = nil
  self._AbyssSystem = nil
  self.bIsActive = false
  self.OnAbyssDataReadyRefreshDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_AAGUI_AbyssGlimpseUISystem:OnInitialize(WaitingList)
  local ActivityUIModule = self:GetOtherSubModule("ActivityUI")
  self._ActivityMainUISystem = ActivityUIModule and ActivityUIModule:GetSubModuleSystem("ActivityUI_Main") or nil
  self._AbyssSystem = self:GetOtherSubModule("AbyssSystem")
  if not self._AbyssSystem then
    _SP.Logger.LogWarn("s_CSM_AAGUI_AbyssGlimpseUISystem:OnInitialize AbyssSystem module is nil")
    return
  end
  self._AbyssDataInfoReadyBindID = self._AbyssSystem:RegisterAbyssDataInfoReady(self, self._OnAbyssDataInfoReady)
  self._HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.ActivityAbyssGlimpseUI,
    AudioID = 0
  })
end

function s_CSM_AAGUI_AbyssGlimpseUISystem:OnUnInitialize()
  self.bIsActive = false
  if self._AbyssDataInfoReadyBindID and self._AbyssSystem then
    self._AbyssSystem:UnregisterAbyssDataInfoReady(self._AbyssDataInfoReadyBindID)
  end
  self._AbyssDataInfoReadyBindID = nil
  self.OnAbyssDataReadyRefreshDelegate:RemoveAll()
  self.OnAbyssDataReadyRefreshDelegate = nil
  self._HandleProxy = nil
  self._AbyssSystem = nil
  self._ActivityMainUISystem = nil
  self._ActivityID = 0
end

function s_CSM_AAGUI_AbyssGlimpseUISystem:OnSystemFunctionLoad(Params, WaitingList, SystemFunctionType)
  if Params and Params.SwitcherParams and Params.SwitcherParams.PreparedActivityData then
    return
  end
  if not self._AbyssSystem then
    _SP.Logger.LogWarn("s_CSM_AAGUI_AbyssGlimpseUISystem:OnSystemFunctionLoad AbyssSystem is nil")
    return
  end
  if self._AbyssSystem:IsNetDataReady() then
    return
  end
  self._AbyssSystem:InitNetData(nil)
end

function s_CSM_AAGUI_AbyssGlimpseUISystem:OnSystemFunctionActive(Params, SystemFunctionType)
  self.bIsActive = false
  local SwitcherParams = Params and Params.SwitcherParams or nil
  self:SetActivityID(SwitcherParams and SwitcherParams.ActivityID or 0)
  self.ActivityModule = self:GetOtherSubModule("Activity")
  if not self.ActivityModule then
    _SP.Logger.LogWarn("s_CSM_AAGUI_AbyssGlimpseUISystem:OnSystemFunctionActive ActivitySubModule ActivityModule is nil")
    return
  end
  self.ActivityData = self.ActivityModule:GetActivityData(self._ActivityID)
  if not self.ActivityData then
    _SP.Logger.LogError("s_CSM_AAGUI_AbyssGlimpseUISystem:OnSystemFunctionActive ActivityData is nil")
    return
  end
  self.ActivityTaskModule = self:GetOtherSubModule("ActivityTask")
  if not self.ActivityTaskModule then
    _SP.Logger.LogError("s_CSM_AAGUI_AbyssGlimpseUISystem:OnSystemFunctionActive ActivityTaskModule is nil")
    return
  end
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if not self.RedDotUIModule then
    _SP.Logger.LogError("s_CSM_AAGUI_AbyssGlimpseUISystem:OnSystemFunctionActive RedDotUIModule is nil")
    return
  end
  if self._AbyssSystem then
    self.AbyssID = self._AbyssSystem:GetActivePermnantAbyssID()
    self.RotationAbyssID = self._AbyssSystem:GetActiveRotationAbyssID()
  end
  self.bIsActive = true
  self.ViewModel:OpenWidget("UMG_ActivityAbyssGlimpse_Main")
end

local function SortActivityTaskData(LeftTask, RightTask)
  return LeftTask.MaxCount < RightTask.MaxCount
end

function s_CSM_AAGUI_AbyssGlimpseUISystem:ExecuteJump()
  if self._ActivityMainUISystem and self._ActivityMainUISystem:IsActivityPageOperationBlocked() then
    return
  end
  if not self.ActivityData then
    return
  end
  self:_MarkRotationOpenRedDotRead()
  self:ExitSystemForJump()
  self.ActivityModule:ExecuteActivityJump(self._ActivityID, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
end

function s_CSM_AAGUI_AbyssGlimpseUISystem:ExitSystemForJump()
  if self._HandleProxy ~= nil then
    self._HandleProxy:TryExitSystemToCriticalGroup()
  end
end

function s_CSM_AAGUI_AbyssGlimpseUISystem:GetActivityInfo()
  if not self.ActivityData then
    _SP.Logger.LogError("s_CSM_AAGUI_AbyssGlimpseUISystem:GetActivityInfo ActivityTable is nil")
    return nil
  end
  local ActivityInfo = {
    Title = self.ActivityData.Name or 0,
    Desc = self.ActivityData.Desc or 0,
    StartTime = self.ActivityData.StartTime or 0,
    EndTime = self.ActivityData.EndTime or 0
  }
  return ActivityInfo
end

function s_CSM_AAGUI_AbyssGlimpseUISystem:OnSystemFunctionUpdate(Params, Reason, SystemFunctionType)
  local SwitcherParams = Params and Params.SwitcherParams or nil
  if SwitcherParams and SwitcherParams.ActivityID ~= nil then
    self:SetActivityID(SwitcherParams.ActivityID)
  end
end

function s_CSM_AAGUI_AbyssGlimpseUISystem:OnSystemFunctionDeActive(Params, SystemFunctionType)
  self.bIsActive = false
  self._ActivityID = 0
  self.ViewModel:CloseWidget("UMG_ActivityAbyssGlimpse_Main")
end

function s_CSM_AAGUI_AbyssGlimpseUISystem:_MarkRotationOpenRedDotRead()
  if not self:IsAbyssDataReady() or not self.RedDotUIModule then
    return
  end
  local RedDotConfigID = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Abyss_RotationOpen_New
  if type(RedDotConfigID) ~= "number" or RedDotConfigID <= 0 then
    return
  end
  local RotationAbyssID = self._AbyssSystem:GetActiveRotationAbyssID()
  if type(RotationAbyssID) ~= "number" or RotationAbyssID <= 0 then
    return
  end
  self.RedDotUIModule:MarkDynamicRedDotRead(RedDotConfigID, {RotationAbyssID})
end

function s_CSM_AAGUI_AbyssGlimpseUISystem:_OnAbyssDataInfoReady()
  if not self.bIsActive or not self._AbyssSystem then
    return
  end
  self.AbyssID = self._AbyssSystem:GetActivePermnantAbyssID()
  self.RotationAbyssID = self._AbyssSystem:GetActiveRotationAbyssID()
  self.OnAbyssDataReadyRefreshDelegate:Broadcast()
end

function s_CSM_AAGUI_AbyssGlimpseUISystem:_GetLayerProgress(AbyssID)
  if not self._AbyssSystem or not AbyssID then
    return PLACEHOLDER_PROGRESS, PLACEHOLDER_PROGRESS
  end
  local AbyssInfo = self._AbyssSystem:GetAbyssInfoByID(AbyssID)
  if not AbyssInfo or not AbyssInfo.LayerList then
    return PLACEHOLDER_PROGRESS, PLACEHOLDER_PROGRESS
  end
  local MaxProgress = _SP.SPUtil.CountTableNum(AbyssInfo.LayerList)
  local CurProgress = 0
  for _, LayerInfo in pairs(AbyssInfo.LayerList) do
    if LayerInfo.bPassed then
      CurProgress = CurProgress + 1
    end
  end
  return CurProgress, MaxProgress
end

function s_CSM_AAGUI_AbyssGlimpseUISystem:SetActivityID(ActivityID)
  self._ActivityID = tonumber(ActivityID) or 0
end

function s_CSM_AAGUI_AbyssGlimpseUISystem:GetActivityID()
  return self._ActivityID
end

function s_CSM_AAGUI_AbyssGlimpseUISystem:IsAbyssDataReady()
  if not self._AbyssSystem then
    return false
  end
  return self._AbyssSystem:IsNetDataReady()
end

function s_CSM_AAGUI_AbyssGlimpseUISystem:GetPermanentProgress()
  if not self:IsAbyssDataReady() then
    return PLACEHOLDER_PROGRESS, PLACEHOLDER_PROGRESS
  end
  return self:_GetLayerProgress(self._AbyssSystem:GetActivePermnantAbyssID())
end

function s_CSM_AAGUI_AbyssGlimpseUISystem:GetRotationProgress()
  if not self:IsAbyssDataReady() then
    return PLACEHOLDER_PROGRESS, PLACEHOLDER_PROGRESS
  end
  return self:_GetLayerProgress(self._AbyssSystem:GetActiveRotationAbyssID())
end

function s_CSM_AAGUI_AbyssGlimpseUISystem:GetRotationEndTime()
  if not self:IsAbyssDataReady() then
    return nil
  end
  local AbyssID = self._AbyssSystem:GetActiveRotationAbyssID()
  if not AbyssID then
    return nil
  end
  local AbyssInfo = self._AbyssSystem:GetAbyssInfoByID(AbyssID)
  if not AbyssInfo then
    return nil
  end
  local EndTime = tonumber(AbyssInfo.EndTime) or 0
  if EndTime <= 0 then
    return nil
  end
  return EndTime
end

function s_CSM_AAGUI_AbyssGlimpseUISystem:GetRewardPreviewList()
  if not self:IsAbyssDataReady() then
    return {}
  end
  local AbyssID = self._AbyssSystem:GetActiveRotationAbyssID()
  AbyssID = AbyssID or self._AbyssSystem:GetActivePermnantAbyssID()
  return self:GetRewardPreviewListByAbyssID(AbyssID)
end

function s_CSM_AAGUI_AbyssGlimpseUISystem:GetRewardPreviewListByAbyssID(AbyssID)
  local RewardList = {}
  if not AbyssID then
    return RewardList
  end
  local Config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_AbyssTable, AbyssID)
  if not Config or not Config.AwardDisplay then
    return RewardList
  end
  for _, v in pairs(Config.AwardDisplay) do
    local ItemID, ItemCount = v:match("^(.-)=(.*)$")
    ItemID = tonumber(ItemID)
    ItemCount = tonumber(ItemCount) or 0
    if ItemID and ItemCount > 0 then
      RewardList[#RewardList + 1] = {ItemID = ItemID, ItemCount = ItemCount}
    end
  end
  return RewardList
end

function s_CSM_AAGUI_AbyssGlimpseUISystem:GM_PrintData()
  if not self._AbyssSystem then
    _SP.Logger.LogWarn("[ActivityAbyssGlimpse][GM] AbyssSystem is unavailable")
    return false
  end
  local PermanentAbyssID = self._AbyssSystem:GetActivePermnantAbyssID()
  local RotationAbyssID = self._AbyssSystem:GetActiveRotationAbyssID()
  local PermanentPassed, PermanentTotal = self:GetPermanentProgress()
  local RotationPassed, RotationTotal = self:GetRotationProgress()
  local RotationEndTime = self:GetRotationEndTime()
  local ClockSystem = _SP.GameTimeClockSystem
  local bServerTimeValid = ClockSystem and ClockSystem:IsServerTimeValid() == true or false
  local ServerTime, RemainingSeconds
  if bServerTimeValid then
    ServerTime = ClockSystem:GetGameServerTimeInSeconds()
    if RotationEndTime then
      RemainingSeconds = math.max(0, RotationEndTime - ServerTime)
    end
  end
  local PrintData = {
    bDataReady = self:IsAbyssDataReady(),
    ActivityID = self:GetActivityID(),
    PermanentAbyssID = PermanentAbyssID or "none",
    PermanentPassed = PermanentPassed,
    PermanentTotal = PermanentTotal,
    RotationAbyssID = RotationAbyssID or "none",
    RotationPassed = RotationPassed,
    RotationTotal = RotationTotal,
    RotationEndTime = RotationEndTime or "none",
    bServerTimeValid = bServerTimeValid,
    ServerTime = ServerTime or "unavailable",
    RemainingSeconds = RemainingSeconds or "unavailable",
    RewardSourceAbyssID = RotationAbyssID or PermanentAbyssID or "none",
    RewardPreviewList = self:GetRewardPreviewList()
  }
  _SP.Logger.LogFormat([[
[ActivityAbyssGlimpse][GM] Current snapshot (check bDataReady):
%s]], _SP.TableToString(PrintData, 5))
  return true
end

return s_CSM_AAGUI_AbyssGlimpseUISystem
