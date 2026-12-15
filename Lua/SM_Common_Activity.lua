local SM_Common_Activity = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_Activity.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Activity/SMC_Common_Activity"):New()
SM_Common_Activity.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Activity/SL_Common_Activity"):New()

function SM_Common_Activity:OnInitialize(MainModuleConfig)
  _SP.AudioUtil.LoadAudioEventAssetAsyncByTab(self.SubModuleConfig.AudioIDs, "Activity")
  self.OnOtherActivitySystemActive = _SP.DeclarationUtil.LuaMultiCastDelegate()
  local SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.ActivityMain
  self.bActivityMainParamCheckRegistered = _SP.SystemFunctionController:RegisterSystemParamCheckFunction(SystemFunctionType, self, self._CheckActivityMainSystemParams) == true
  if not self.bActivityMainParamCheckRegistered then
    _SP.Logger.LogError("SM_Common_Activity:OnInitialize failed to register ActivityMain parameter checker")
  end
end

function SM_Common_Activity:OnUnInitialize()
  if self.bActivityMainParamCheckRegistered then
    local SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.ActivityMain
    _SP.SystemFunctionController:UnRegisterSystemParamCheckFunction(SystemFunctionType)
    self.bActivityMainParamCheckRegistered = false
  end
  if self.OnOtherActivitySystemActive then
    self.OnOtherActivitySystemActive:RemoveAll()
  end
end

function SM_Common_Activity:GetActivityCenterSystem()
  return self:GetSubModuleSystem("Activity_Center")
end

function SM_Common_Activity:GetActivityMainSystem()
  return self:GetSubModuleSystem("Activity_Main")
end

function SM_Common_Activity:_ExtractActivityMainID(Params)
  local ActiveParams = type(Params) == "table" and Params.ActiveParams or nil
  if type(ActiveParams) ~= "table" then
    return nil, false
  end
  local SystemJumpParams = ActiveParams.SystemJump
  if nil ~= SystemJumpParams then
    local IntArgs = type(SystemJumpParams) == "table" and SystemJumpParams.IntArgs or nil
    if type(IntArgs) == "table" and nil ~= IntArgs[1] then
      return IntArgs[1], true
    end
    return nil, false
  end
  local ActivityMainEntryParams = ActiveParams.ActivityMainEntry
  if nil ~= ActivityMainEntryParams then
    if type(ActivityMainEntryParams) == "table" and nil ~= ActivityMainEntryParams.ActivityID then
      return ActivityMainEntryParams.ActivityID, true
    end
    return nil, false
  end
  return nil, false
end

function SM_Common_Activity:_ShowActivityNotOpenToast()
  local Popup = self:GetOtherSubModule("Popup")
  if Popup then
    Popup:ShowToastWidgetByID(self.SubModuleConfig.ActivityNotOpenToastID)
  end
end

function SM_Common_Activity:_CheckActivityMainSystemParams(Params, SwitchSource)
  local ActivityIDParam, bHasActivityID = self:_ExtractActivityMainID(Params)
  if not bHasActivityID then
    return true
  end
  local ActivityID = tonumber(ActivityIDParam)
  if nil == ActivityID or ActivityID <= 0 or ActivityID ~= math.floor(ActivityID) then
    return false, string.format("Invalid ActivityID: %s", tostring(ActivityIDParam))
  end
  local ActivityCenterSystem = self:GetActivityCenterSystem()
  if nil == ActivityCenterSystem then
    return false, "Activity center system is unavailable"
  end
  local ActivityData = ActivityCenterSystem:GetActivityDataRef(ActivityID)
  if not (nil ~= ActivityData and ActivityData:IsValid()) or ActivityData:IsExpired() then
    if SwitchSource ~= _SP.SystemFunctionController.Config.SwitchSource.None then
      self:_ShowActivityNotOpenToast()
    end
    return false, string.format("Activity is unavailable, ActivityID: %d", ActivityID)
  end
  return true
end

function SM_Common_Activity:OnOtherActivitySubSystemActive(ActivityID, ActivitySubSystem, bCanNotFocus)
  if ActivitySubSystem and ActivitySubSystem.WidgetBP then
    ActivitySubSystem.bActivityDetailCanNotFocus = true == bCanNotFocus
  end
  self.OnOtherActivitySystemActive:Broadcast(ActivityID, ActivitySubSystem, bCanNotFocus)
end

function SM_Common_Activity:RegisterActivityListUpdateDelegate(LuaObject, Callback, ...)
  return self:GetActivityCenterSystem():RegisterActivityListUpdateDelegate(LuaObject, Callback, ...)
end

function SM_Common_Activity:UnRegisterActivityListUpdateDelegate(BindID)
  self:GetActivityCenterSystem():UnRegisterActivityListUpdateDelegate(BindID)
end

function SM_Common_Activity:RegisterActivityDataUpdateDelegate(LuaObject, Callback, ...)
  return self:GetActivityCenterSystem():RegisterActivityDataUpdateDelegate(LuaObject, Callback, ...)
end

function SM_Common_Activity:UnRegisterActivityDataUpdateDelegate(BindID)
  self:GetActivityCenterSystem():UnRegisterActivityDataUpdateDelegate(BindID)
end

function SM_Common_Activity:RegisterActivityExpiredDelegate(LuaObject, Callback, ...)
  return self:GetActivityCenterSystem():RegisterActivityExpiredDelegate(LuaObject, Callback, ...)
end

function SM_Common_Activity:UnRegisterActivityExpiredDelegate(BindID)
  self:GetActivityCenterSystem():UnRegisterActivityExpiredDelegate(BindID)
end

function SM_Common_Activity:RegisterActivityUnlockResultDelegate(LuaObject, Callback, ...)
  return self:GetActivityCenterSystem():RegisterActivityUnlockResultDelegate(LuaObject, Callback, ...)
end

function SM_Common_Activity:UnRegisterActivityUnlockResultDelegate(BindID)
  self:GetActivityCenterSystem():UnRegisterActivityUnlockResultDelegate(BindID)
end

function SM_Common_Activity:RegisterOtherActivitySystemActiveDelegate(LuaObject, Callback, ...)
  return self.OnOtherActivitySystemActive:Register(LuaObject, Callback, ...)
end

function SM_Common_Activity:UnRegisterOtherActivitySystemActiveDelegate(BindID)
  self.OnOtherActivitySystemActive:UnRegister(BindID)
end

function SM_Common_Activity:RequestActivityList()
  self:GetActivityCenterSystem():RequestActivityList()
end

function SM_Common_Activity:RequestUnlockActivity(ActivityID, bClientCheck)
  self:GetActivityCenterSystem():RequestUnlockActivity(ActivityID, bClientCheck)
end

function SM_Common_Activity:GetAllActivityList()
  return self:GetActivityCenterSystem():GetAllActivityList()
end

function SM_Common_Activity:GetActivityData(ActivityID)
  return self:GetActivityCenterSystem():GetActivityData(ActivityID)
end

function SM_Common_Activity:GetLimitTimeActivityList()
  return self:GetActivityCenterSystem():GetLimitTimeActivityList()
end

function SM_Common_Activity:GetUnlimitTimeActivityList()
  return self:GetActivityCenterSystem():GetUnlimitTimeActivityList()
end

function SM_Common_Activity:IsActivityUnlocked(ActivityID)
  return self:GetActivityCenterSystem():IsActivityUnlocked(ActivityID)
end

function SM_Common_Activity:CanUnlockActivity(ActivityID)
  return self:GetActivityCenterSystem():CanUnlockActivity(ActivityID)
end

function SM_Common_Activity:IsActivityFinished(ActivityID)
  return self:GetActivityCenterSystem():IsActivityFinished(ActivityID)
end

function SM_Common_Activity:CanUnlockActivityClientCheck(ActivityID)
  return self:GetActivityCenterSystem():CanUnlockActivityClientCheck(ActivityID)
end

function SM_Common_Activity:CanPreUnlockActivity(ActivityID)
  return self:GetActivityCenterSystem():CanPreUnlockActivity(ActivityID)
end

function SM_Common_Activity:IsActivityTasksFinished(ActivityID)
  return self:GetActivityCenterSystem():IsActivityTasksFinished(ActivityID)
end

function SM_Common_Activity:GetActivityTaskStateDetails(ActivityID)
  return self:GetActivityCenterSystem():GetActivityTaskStateDetails(ActivityID)
end

function SM_Common_Activity:GetActivityUnlockTaskInfo(ActivityID)
  return self:GetActivityCenterSystem():GetActivityUnlockTaskInfo(ActivityID)
end

function SM_Common_Activity:IsActivityPreUnlockTaskFinished(ActivityID)
  return self:GetActivityCenterSystem():IsActivityPreUnlockTaskFinished(ActivityID)
end

function SM_Common_Activity:IsActivityRecommendTaskFinished(ActivityID)
  return self:GetActivityCenterSystem():IsActivityRecommendTaskFinished(ActivityID)
end

function SM_Common_Activity:ExecuteActivityJump(ActivityID, SwitchReason)
  self:GetActivityCenterSystem():ExecuteActivityJump(ActivityID, SwitchReason)
end

function SM_Common_Activity:CanExecuteActivityJump(ActivityID)
  return self:GetActivityCenterSystem():CanExecuteActivityJump(ActivityID)
end

function SM_Common_Activity:GetActivityMainController()
  local ActivityUIModule = self:GetOtherSubModule("ActivityUI")
  local ViewModel = ActivityUIModule and ActivityUIModule:GetViewModel()
  return ViewModel and ViewModel:GetWidgetLuaObject("UMG_Activity_Main")
end

function SM_Common_Activity:AddActivityDetailCurrencyFocusObserver(...)
  local Controller = self:GetActivityMainController()
  if Controller then
    Controller:AddActivityDetailCurrencyFocusObserver(...)
  end
end

function SM_Common_Activity:RemoveActivityDetailCurrencyFocusObserver()
  local Controller = self:GetActivityMainController()
  if Controller then
    Controller:RemoveActivityDetailCurrencyFocusObserver()
  end
end

function SM_Common_Activity:ShowActivityMainUI()
  self:OpenWidget("UMG_Common_Activity_Main")
end

function SM_Common_Activity:HideActivityMainUI()
  self:CloseWidget("UMG_Common_Activity_Main")
end

function SM_Common_Activity:UpdateActivityListRedDot()
  local ActivityMain = self:GetSubModuleSystem("Activity_Main")
  ActivityMain:UpdateActivityListRedDot()
end

return SM_Common_Activity
