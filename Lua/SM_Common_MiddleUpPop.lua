local SM_Common_MiddleUpPop = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_MiddleUpPop.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_MiddleUpPop/SMC_Common_MiddleUpPop"):New()
SM_Common_MiddleUpPop.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_MiddleUpPop/SL_Common_MiddleUpPop"):New()
local UMGTypeToOrderKey = {
  [1] = {
    OrderKey = "AdventureLevelUp",
    IsFullScreen = false
  },
  [2] = {
    OrderKey = "RegionUnlock",
    IsFullScreen = false
  },
  [3] = {OrderKey = "POI", IsFullScreen = false},
  [4] = {OrderKey = "TaskNormal", IsFullScreen = false},
  [5] = {
    OrderKey = "WorldLevelUp",
    IsFullScreen = false
  },
  [6] = {
    OrderKey = "SystemUnlock",
    IsFullScreen = true
  },
  [10] = {
    OrderKey = "RegionalProgressFeedback",
    IsFullScreen = false
  }
}

function SM_Common_MiddleUpPop:OnConstruct(MainModuleConfig)
end

function SM_Common_MiddleUpPop:OnInitialize(MainModuleConfig)
  _SP.AudioUtil.LoadAudioEventAssetAsyncByTab(self.SubModuleConfig.AudioIDs, "MidUpPopModule")
end

function SM_Common_MiddleUpPop:OnUnInitialize()
  _SP.AudioUtil.ReleaseAudioEventAssetByTab(self.SubModuleConfig.AudioIDs)
end

function SM_Common_MiddleUpPop:GetMiddleUpPopSys()
  return self:GetSubModuleSystem("MiddleUpPop")
end

function SM_Common_MiddleUpPop:GetSystemUnlockPopupSys()
  return self:GetSubModuleSystem("SystemUnlockPopup")
end

function SM_Common_MiddleUpPop:NeedAutoTickSystem()
  return true
end

function SM_Common_MiddleUpPop:RemoveCurPopUp(bIgnoreCloseWidget)
  if self:GetMiddleUpPopSys() then
    self:GetMiddleUpPopSys():RemovePopUpCur(bIgnoreCloseWidget)
  end
end

function SM_Common_MiddleUpPop:ShowMiddlePopUp(type, ShowData, bMergeShowData)
  local PopupQueue = self:GetOtherSubModule("PopupQueue")
  if not PopupQueue then
    _SP.Logger.LogError("[SM_Common_MiddleUpPop] ShowMiddlePopUp - PopupQueue not found, type=%s", tostring(type))
    return
  end
  local OrderKeyMap = UMGTypeToOrderKey[type] or {OrderKey = "TaskNormal", IsFullScreen = false}
  _SP.Logger.LogFormat("[SM_Common_MiddleUpPop] ShowMiddlePopUp - enqueue LevelA, type=%s, orderKey=%s", tostring(type), OrderKeyMap.OrderKey)
  if OrderKeyMap.IsFullScreen then
    PopupQueue:EnqueueFullScreen(type, ShowData, self:GetSystemUnlockPopupSys(), OrderKeyMap.OrderKey)
  else
    PopupQueue:EnqueueLevelA(type, ShowData, self, OrderKeyMap.OrderKey, nil, bMergeShowData)
  end
end

function SM_Common_MiddleUpPop:OnPopupConsumePreCheck(Request)
  _SP.Logger.LogFormat("[SM_Common_MiddleUpPop] OnPopupConsumePreCheck - type=%s, level=%s", tostring(Request.PopupType), tostring(Request.Level))
  if self:GetMiddleUpPopSys() then
    return self:GetMiddleUpPopSys():OnQueueConsumePreTest()
  end
  return false
end

function SM_Common_MiddleUpPop:OnPopupConsume(Request)
  _SP.Logger.LogFormat("[SM_Common_MiddleUpPop] OnPopupConsume - type=%s, level=%s", tostring(Request.PopupType), tostring(Request.Level))
  if self:_IsStalePOIStartPopup(Request) then
    local PopupQueue = self:GetOtherSubModule("PopupQueue")
    if PopupQueue then
      PopupQueue:NotifyLevelAFinished(self)
    end
    return
  end
  if self:GetMiddleUpPopSys() then
    self:GetMiddleUpPopSys():AddPopUpSingle(Request.PopupType, Request.ShowData, Request.Level)
  end
end

function SM_Common_MiddleUpPop:OnPopupPause(Request)
  _SP.Logger.Log("[SM_Common_MiddleUpPop] OnPopupPause - LevelA popup paused by FullScreen")
  if self:GetMiddleUpPopSys() and self:GetMiddleUpPopSys().CurrentDataItem then
    self:GetMiddleUpPopSys().CurrentDataItem:PauseAnimation()
  end
end

function SM_Common_MiddleUpPop:OnPopupResume(Request)
  _SP.Logger.Log("[SM_Common_MiddleUpPop] OnPopupResume - LevelA popup resumed")
  if self:GetMiddleUpPopSys() and self:GetMiddleUpPopSys().CurrentDataItem then
    self:GetMiddleUpPopSys().CurrentDataItem:ResumeAnimation()
  end
end

function SM_Common_MiddleUpPop:OnPopupFinishEarly(Request)
  local MUPSys = self:GetMiddleUpPopSys()
  if not MUPSys or not Request then
    _SP.Logger.LogError("[SM_Common_MiddleUpPop] OnPopupFinishEarly - system or request is nil")
    return false
  end
  return MUPSys:FinishPopupEarly(Request.PopupType, Request.Level)
end

function SM_Common_MiddleUpPop:OnPopupMergeData(popupType, oldShowData, newShowData)
  if popupType == self.SubModuleConfig.UMGType.AdventureLevelUp then
    oldShowData[2] = newShowData[2]
    oldShowData[4] = newShowData[4]
  end
  return true
end

function SM_Common_MiddleUpPop:_IsStalePOIStartPopup(Request)
  local UMGType = self.SubModuleConfig.UMGType
  local ShowData = Request.ShowData
  if type(ShowData) ~= "table" then
    return false
  end
  if Request.PopupType == UMGType.POI then
    if 0 ~= tonumber(ShowData[2]) then
      return false
    end
  elseif Request.PopupType ~= UMGType.POIHunt then
    return false
  end
  local TaskID = tonumber(ShowData[1])
  local TaskSystem = _SP.ModuleManager:GetSubModule("GameTaskSystem")
  local TaskInfoSystem = TaskSystem and TaskSystem:GetSubModuleSystem("TaskInfoSystem")
  if not TaskID or not TaskInfoSystem then
    return false
  end
  if TaskInfoSystem:IsTaskFinished(_SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest, TaskID) then
    _SP.Logger.LogWithGFrameNumber("[SM_Common_MiddleUpPop] Drop stale POI start popup, type=%s, TaskID=%s", tostring(Request.PopupType), tostring(TaskID))
    return true
  end
  return false
end

function SM_Common_MiddleUpPop:OnMiddleUpReady()
  local PopupQueue = self:GetOtherSubModule("PopupQueue")
  if not PopupQueue then
    return
  end
  _SP.Logger.Log("[SM_Common_MiddleUpPop] OnMiddlePopupFinish - notify LevelA consumer is ready")
  PopupQueue:NotifyConsumerReady(self)
end

function SM_Common_MiddleUpPop:OnPopupTimeout(Request)
  local MUPSys = self:GetMiddleUpPopSys()
  local isExpected = MUPSys and MUPSys.bWidgetDisplaying == true
  if isExpected then
    _SP.Logger.LogWarn("[SM_Common_MiddleUpPop] OnPopupTimeout - expected (widget displaying, animation stuck), type=%s", tostring(Request.PopupType))
  else
    _SP.Logger.LogError("[SM_Common_MiddleUpPop] OnPopupTimeout - unexpected (widget not displaying), type=%s", tostring(Request.PopupType))
  end
  if not MUPSys then
    local PopupQueue = self:GetOtherSubModule("PopupQueue")
    if PopupQueue then
      PopupQueue:NotifyLevelAFinished(self)
    end
    return
  end
  MUPSys.CurrentWaitingList = {}
  MUPSys:RemovePopUpCur()
  MUPSys.TagHandleID = {}
  MUPSys.CurWidgetDataTab = {}
  MUPSys.DelayAddPopUpSingleInfo = {}
  for k, v in pairs(MUPSys.DataItemCacheTable) do
    if v then
      local ok, err = pcall(function()
        v:CloseWidget()
      end)
      if not ok then
        _SP.Logger.LogError(string.format("[SM_Common_MiddleUpPop] OnPopupTimeout - cache cleanup error %s: %s", tostring(k), tostring(err)))
      end
    end
  end
  MUPSys.DataItemCacheTable = {}
end

function SM_Common_MiddleUpPop:OnMiddlePopupFinish()
  local PopupQueue = self:GetOtherSubModule("PopupQueue")
  if not PopupQueue then
    return
  end
  _SP.Logger.Log("[SM_Common_MiddleUpPop] OnMiddlePopupFinish - notify LevelA ConsumeFinished")
  PopupQueue:NotifyLevelAFinished(self)
end

return SM_Common_MiddleUpPop
