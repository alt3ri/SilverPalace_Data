local WaitingList = require("Global.Common.WaitingList")
local s_CSM_A_Activity_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_A_Activity_Main:OnConstruct(waitingList)
end

function s_CSM_A_Activity_Main:OnInitialize(waitingList)
  self.StartUpArgs = nil
  self.SelectActivityIndex = -1
  self.PreSelectActivityIndex = -1
  self.bSelectLimitTime = false
  self.SelectActivityID = 0
  self.SubActivityEventBind = {}
  self.bIsActive = false
  self.LimitTimeActivityList = {}
  self.UnLimitTimeActivityList = {}
  self.LimitTimeActivityID2Index = {}
  self.UnLimitTimeActivityID2Index = {}
  self.ActivityHub = self.SubModuleConfig.ActivityHub
  self.TabBtnRedDotUpdateDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.TabClickedCompletedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.WaitingListKey = "ActivityMain_Request"
  self.WaitingListHandle = nil
  self.BindIDActivityListUpdate = self.ParentSubModule:RegisterActivityListUpdateDelegate(self, self.OnActivityListUpdate)
  self.BindIDActivityUnlockResult = self.ParentSubModule:RegisterActivityUnlockResultDelegate(self, self.OnActivityUnlockResult)
end

function s_CSM_A_Activity_Main:OnInitializeNetworkData(waitingList)
end

function s_CSM_A_Activity_Main:OnActive()
end

function s_CSM_A_Activity_Main:OnClear(waitingList)
end

function s_CSM_A_Activity_Main:OnUnInitialize()
  if self.BindIDActivityListUpdate then
    self.ParentSubModule:UnRegisterActivityListUpdateDelegate(self.BindIDActivityListUpdate)
    self.BindIDActivityListUpdate = nil
  end
  if self.BindIDActivityUnlockResult then
    self.ParentSubModule:UnRegisterActivityUnlockResultDelegate(self.BindIDActivityUnlockResult)
    self.BindIDActivityUnlockResult = nil
  end
end

function s_CSM_A_Activity_Main:RegisterTabBtnRedDotUpdateDelegate(Object, Callback)
  self.TabBtnRedDotUpdateDelegate:Register(Object, Callback)
end

function s_CSM_A_Activity_Main:RegisterTabClickedCompletedDelegate(Object, Callback)
  self.TabClickedCompletedDelegate:Register(Object, Callback)
end

function s_CSM_A_Activity_Main:OnActivityListUpdate()
  _SP.Logger.Log("s_CSM_A_Activity_Main:OnActivityListUpdate")
  if self.WaitingListHandle then
    _SP.Logger.Log("s_CSM_A_Activity_Main:OnActivityListUpdate OnWaitingOver")
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
  self:InitActivityList()
  if not self.bIsActive then
    return
  end
  if not self.StartUpArgs then
    self.StartUpArgs = {}
  end
  self.StartUpArgs.ActivityIndex = 1
  self.StartUpArgs.bLimitTime = self.bHasLimitTimeActivity
  if self.SelectActivityID > 0 then
    local NewSelectIndex, NewSelectLimitTime = self:GetValidActivityIndex(self.SelectActivityID)
    if NewSelectIndex > 0 then
      self.StartUpArgs.ActivityIndex = NewSelectIndex
      self.StartUpArgs.bLimitTime = NewSelectLimitTime
    end
  end
  local UIController = self.ViewModel:GetWidgetLuaObject(self.ActivityHub.WidgetName)
  UIController:OnActivityListUpdate()
end

function s_CSM_A_Activity_Main:OnActivityUnlockResult(ActivityID, bSucceed)
  _SP.Logger.LogFormat("s_CSM_A_Activity_Main:OnActivityUnlockResult ActivityID:%d, bSucceed:%s", ActivityID, tostring(bSucceed))
  if not self.bIsActive then
    return
  end
  if ActivityID ~= self.SelectActivityID then
    return
  end
  local UIController = self.ViewModel:GetWidgetLuaObject(self.ActivityHub.WidgetName)
  UIController:OnActivityUnlockResult(ActivityID, bSucceed)
end

function s_CSM_A_Activity_Main:InitActivityList()
  local ActivityCenterSystem = self.ParentSubModule:GetActivityCenterSystem()
  if not ActivityCenterSystem then
    _SP.Logger.LogError("s_CSM_A_Activity_Main:InitActivityList ActivityCenterSystem is nil!!!")
    return
  end
  self.UnLimitTimeActivityList = ActivityCenterSystem:GetUnlimitTimeActivityList()
  self.LimitTimeActivityList = ActivityCenterSystem:GetLimitTimeActivityList()
  self.bHasLimitTimeActivity = false
  self.bHasUnlimitTimeActivity = false
  for Index, ActivityData in ipairs(self.LimitTimeActivityList) do
    self.bHasLimitTimeActivity = true
    self.LimitTimeActivityID2Index[ActivityData.ActivityID] = Index
  end
  for Index, ActivityData in ipairs(self.UnLimitTimeActivityList) do
    self.bHasUnlimitTimeActivity = true
    self.UnLimitTimeActivityID2Index[ActivityData.ActivityID] = Index
  end
end

function s_CSM_A_Activity_Main:ShowActivityByStartUpArgs()
  local UIController = self.ViewModel:GetWidgetLuaObject(self.ActivityHub.WidgetName)
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    UIController:InitSetNextNavigationTo()
  else
    UIController:ShowActivityByIndex(self.StartUpArgs.ActivityIndex, self.StartUpArgs.bLimitTime)
  end
end

function s_CSM_A_Activity_Main:GenStartUpArgs(Params, bUseActiveParams)
  local StartArgs = {
    ActivityIndex = 1,
    bLimitTime = self.bHasLimitTimeActivity
  }
  local ActivityID = 0 or 0
  if bUseActiveParams then
    if Params.ActiveParams.SystemJump then
      local ParamList = Params.ActiveParams.SystemJump.IntArgs
      ActivityID = ParamList and ParamList[1] or 0
    elseif Params.ActiveParams.ActivityMainEntry then
      ActivityID = Params.ActiveParams.ActivityMainEntry.ActivityID or 0
    end
  else
    local ActivityID = not Params.SwitcherParams or Params.SwitcherParams.SelectActivityID or 0
  end
  local ActivityIndex, bLimitTime = self:GetValidActivityIndex(ActivityID)
  if 0 == ActivityIndex then
    ActivityIndex = 1
    bLimitTime = self.bHasLimitTimeActivity
  end
  StartArgs.ActivityIndex = ActivityIndex
  StartArgs.bLimitTime = bLimitTime
  return StartArgs
end

function s_CSM_A_Activity_Main:GetStartUpArgs()
  return self.StartUpArgs
end

function s_CSM_A_Activity_Main:GetValidActivityIndex(ActivityID)
  ActivityID = ActivityID or 0
  local ValidIndex, bLimitTime = 0, false
  ValidIndex = self.LimitTimeActivityID2Index[ActivityID] or 0
  if ValidIndex > 0 then
    bLimitTime = true
  else
    ValidIndex = self.UnLimitTimeActivityID2Index[ActivityID] or 0
    if ValidIndex > 0 then
      bLimitTime = false
    end
  end
  return ValidIndex, bLimitTime
end

function s_CSM_A_Activity_Main:GetSelectActivityIndex()
  return self.PreSelectActivityIndex, self.SelectActivityIndex, self.bSelectLimitTime
end

function s_CSM_A_Activity_Main:SetSelectActivityIndex(ActivityIndex, bLimitTime)
  self.bSelectLimitTime = bLimitTime or false
  self.PreSelectActivityIndex = self.SelectActivityIndex
  self.SelectActivityIndex = ActivityIndex or 0
  if self.bSelectLimitTime and self.LimitTimeActivityList[ActivityIndex] then
    self.SelectActivityID = self.LimitTimeActivityList[ActivityIndex].ActivityID
  elseif not self.bSelectLimitTime and self.UnLimitTimeActivityList[ActivityIndex] then
    self.SelectActivityID = self.UnLimitTimeActivityList[ActivityIndex].ActivityID
  end
  if self.SelectActivityID <= 0 then
    _SP.Logger.LogError("s_CSM_A_Activity_Main:SetSelectActivityIndex Error!!! ActivityIndex:%s and bLimitTime:%s mismatch", tostring(ActivityIndex), tostring(bLimitTime))
  end
end

function s_CSM_A_Activity_Main:SetSelectActivityID(ActivityID)
  self.SelectActivityID = ActivityID or 0
end

function s_CSM_A_Activity_Main:GetSelectActivityID()
  return self.SelectActivityID or 0
end

function s_CSM_A_Activity_Main:GetSelectActivityData()
  if self.bSelectLimitTime then
    return self.LimitTimeActivityList[self.SelectActivityIndex]
  else
    return self.UnLimitTimeActivityList[self.SelectActivityIndex]
  end
end

function s_CSM_A_Activity_Main:OnOtherActivitySubSystemActive(ActivityID, ActivitySubSystem)
  ActivityID = ActivityID or 0
  local OtherActivitySubModule = ActivitySubSystem and ActivitySubSystem.ParentSubModule or nil
  if OtherActivitySubModule then
    if type(OtherActivitySubModule.GetActivityWidgetLuaObject) == "function" then
      self:OnAddActivityWidget(ActivityID, OtherActivitySubModule:GetActivityWidgetLuaObject())
    else
      _SP.Logger.LogError("s_CSM_A_Activity_Main:OnOtherActivitySubSystemActive Error!!! OtherActivitySubModule dose not implements GetActivityWidgetLuaObject, ActivityID:%d", ActivityID)
    end
    if "function" == type(OtherActivitySubModule.RegisterRedDotUpdate) then
      OtherActivitySubModule:RegisterRedDotUpdate(self, self.OnUpdateRedDot)
    end
    if "function" == type(OtherActivitySubModule.HasRedPoint) then
      local HasRedPoint = OtherActivitySubModule:HasRedPoint()
      local Index, _ = self:GetValidActivityIndex(ActivityID)
      self.TabBtnRedDotUpdateDelegate:Broadcast(Index, HasRedPoint)
    end
  else
    _SP.Logger.LogError("s_CSM_A_Activity_Main:OnOtherActivitySubSystemActive Error!!! OtherSubSystem.ParentModule is nil, ActivityID:%d", ActivityID)
  end
end

function s_CSM_A_Activity_Main:OnAddActivityWidget(ActivityID, ActivityDetailUIController)
  ActivityID = ActivityID or 0
  local ActivityData = self.ParentSubModule:GetActivityCenterSystem():GetActivityData(ActivityID)
  if ActivityData then
    local bSetNowChild = false
    local CurrentSelectActivityData = self:GetSelectActivityData()
    if CurrentSelectActivityData and ActivityData.ActivityID == CurrentSelectActivityData.ActivityID then
      bSetNowChild = true
    end
    local ActivityUIController = self.ViewModel:GetWidgetLuaObject(self.ActivityHub.WidgetName)
    ActivityUIController:AddActivityWidgetToPanelContent(ActivityData.ClientSystemType, ActivityDetailUIController, bSetNowChild)
  else
    _SP.Logger.LogError("c_UMG_Common_Activity_Main:OnActivityDetailWidgetActive ActivityData is nil!!! ActivityID:%d", ActivityID)
  end
end

function s_CSM_A_Activity_Main:GetSelectActivityInfoFeatureKey()
  local ActivityData = self:GetSelectActivityData()
  return ActivityData and ActivityData.FeatureKey or ""
end

function s_CSM_A_Activity_Main:ProcessTabClicked()
  if not self.SwitcherHandle then
    _SP.Logger.LogError("s_CSM_A_Activity_Main:ProcessTabClicked Error!!! Switcher Handle is nil")
    return
  end
  local ActivityData = self:GetSelectActivityData()
  if not ActivityData then
    _SP.Logger.LogError("s_CSM_A_Activity_Main:ProcessTabClicked Error!!! cant find ActivityData ")
    return
  end
  local SystemFunctionTypeList = {
    self.ActivityHub.SystemFunctionType,
    ActivityData.ClientSystemType
  }
  self.SwitcherHandle:SetSwitcherParams(ActivityData.ClientSystemType, {
    WidgetName = ActivityData.UMGName,
    ActivityID = ActivityData.ActivityID
  })
  self.SwitcherHandle:SetSystemFunctionActive(SystemFunctionTypeList)
  local ActivitySubModuleName = _SP.SystemFunctionController:GetSystemSubModuleName(ActivityData.ClientSystemType)
  local ActivitySubModule = self:GetOtherSubModule(ActivitySubModuleName)
  if ActivitySubModule then
    if type(ActivitySubModule.GetActivityWidgetName) == "function" then
      ActivitySubModule:SetActivityID(ActivityData.ActivityID)
    else
      _SP.Logger.LogError("s_CSM_A_Activity_Main:ProcessTabClicked Error!!! ActivitySubModule does NOT implements SetActivityID, module name:%s, SystemFunctionType:%d", ActivitySubModuleName, ActivityData.ClientSystemType)
    end
  end
end

function s_CSM_A_Activity_Main:OnUpdateRedDot()
  self:UpdateActivityListRedDot()
end

function s_CSM_A_Activity_Main:UpdateActivityListRedDot()
  for Index, ActivityData in ipairs(self.UnLimitTimeActivityList) do
    local ActivitySubModuleName = _SP.SystemFunctionController:GetSystemSubModuleName(ActivityData.ClientSystemType)
    if _SP.SPUtil.IsNullOrEmpty(ActivitySubModuleName) then
      _SP.Logger.LogError("s_CSM_A_Activity_Main:UpdateActivityListRedDot can find submodule !!! SystemFunctionType:%d", ActivityData.ClientSystemType)
    else
      local ActivitySubModule = self:GetOtherSubModule(ActivitySubModuleName)
      if not ActivitySubModule then
        _SP.Logger.LogWarn("s_CSM_A_Activity_Main:UpdateActivityListRedDot ActivitySubModule:%s is nil!!! ", ActivitySubModuleName)
      elseif type(ActivitySubModule.HasRedDot) == "function" then
        local HasRedDot = ActivitySubModule:HasRedDot()
        self.TabBtnRedDotUpdateDelegate:Broadcast(Index, HasRedDot)
      end
    end
  end
  for Index, ActivityData in ipairs(self.LimitTimeActivityList) do
    local ActivitySubModuleName = _SP.SystemFunctionController:GetSystemSubModuleName(ActivityData.ClientSystemType)
    if _SP.SPUtil.IsNullOrEmpty(ActivitySubModuleName) then
      _SP.Logger.LogError("s_CSM_A_Activity_Main:UpdateActivityListRedDot can find submodule !!! SystemFunctionType:%d", ActivityData.ClientSystemType)
    else
      local ActivitySubModule = self:GetOtherSubModule(ActivitySubModuleName)
      if not ActivitySubModule then
        _SP.Logger.LogWarn("s_CSM_A_Activity_Main:UpdateActivityListRedDot ActivitySubModule:%s is nil!!! ", ActivitySubModuleName)
      elseif type(ActivitySubModule.HasRedDot) == "function" then
        local HasRedDot = ActivitySubModule:HasRedDot()
        self.TabBtnRedDotUpdateDelegate:Broadcast(Index, HasRedDot)
      end
    end
  end
end

function s_CSM_A_Activity_Main:TryExitAllSystem()
  self:TryExitSystem()
end

function s_CSM_A_Activity_Main:TryExitSystem()
  if self.SwitcherHandle ~= nil then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

return s_CSM_A_Activity_Main
