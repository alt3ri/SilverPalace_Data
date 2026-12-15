local s_CSM_MRA_MultiRewardActivityUISystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_MRA_MultiRewardActivityUISystem:OnConstruct(WaitingList)
  self._HandleProxy = nil
  self._MultiRewardActivityModule = nil
  self._ActivityModule = nil
  self._ActivityMainUISystem = nil
  self._ActivityID = 0
  self._WidgetName = nil
  self._MultiRewardPlayType = nil
  self._MultiRewardTargetID = nil
end

function s_CSM_MRA_MultiRewardActivityUISystem:OnInitialize(WaitingList)
  self._MultiRewardActivityModule = self:GetOtherSubModule("MultiRewardActivity")
  self._ActivityModule = self:GetOtherSubModule("Activity")
  local ActivityUIModule = self:GetOtherSubModule("ActivityUI")
  self._ActivityMainUISystem = ActivityUIModule and ActivityUIModule:GetSubModuleSystem("ActivityUI_Main") or nil
  self._WidgetName = self.ParentSubModule:GetActivityWidgetName()
  if not self._MultiRewardActivityModule then
    _SP.Logger.LogWarn("s_CSM_MRA_MultiRewardActivityUISystem:OnInitialize MultiRewardActivity module is unavailable")
  end
  if not self._ActivityModule then
    _SP.Logger.LogWarn("s_CSM_MRA_MultiRewardActivityUISystem:OnInitialize Activity module is unavailable")
  end
  if not self._ActivityMainUISystem then
    _SP.Logger.LogWarn("s_CSM_MRA_MultiRewardActivityUISystem:OnInitialize ActivityUI_Main is unavailable")
  end
  self._HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.MultiRewardActivityUI,
    AudioID = 0
  })
end

function s_CSM_MRA_MultiRewardActivityUISystem:OnUnInitialize()
  self:_SetActivityID(0)
  self._HandleProxy = nil
  self._MultiRewardActivityModule = nil
  self._ActivityModule = nil
  self._ActivityMainUISystem = nil
  self._WidgetName = nil
end

function s_CSM_MRA_MultiRewardActivityUISystem:OnSystemFunctionActive(Params, SystemFunctionType)
  local SwitcherParams = Params and Params.SwitcherParams or nil
  self._WidgetName = SwitcherParams and SwitcherParams.WidgetName or self.ParentSubModule:GetActivityWidgetName()
  self:SetActivityID(SwitcherParams and SwitcherParams.ActivityID or 0, SwitcherParams and SwitcherParams.TaskID, SwitcherParams and SwitcherParams.PreparedActivityData)
end

function s_CSM_MRA_MultiRewardActivityUISystem:OnSystemFunctionUpdate(Params, Reason, SystemFunctionType)
  local SwitcherParams = Params and Params.SwitcherParams or nil
  if SwitcherParams and SwitcherParams.ActivityID ~= nil then
    if SwitcherParams.WidgetName then
      self._WidgetName = SwitcherParams.WidgetName
    end
    self:SetActivityID(SwitcherParams.ActivityID, SwitcherParams.TaskID, SwitcherParams.PreparedActivityData)
  end
end

function s_CSM_MRA_MultiRewardActivityUISystem:OnSystemFunctionDeActive(Params, SystemFunctionType)
  self:_SetActivityID(0)
end

function s_CSM_MRA_MultiRewardActivityUISystem:SetActivityID(ActivityID, SelectTaskID, PreparedActivityData)
  self:_SetActivityID(ActivityID, SelectTaskID, PreparedActivityData)
end

function s_CSM_MRA_MultiRewardActivityUISystem:GetActivityID()
  return self._ActivityID
end

function s_CSM_MRA_MultiRewardActivityUISystem:GetBackgroundWidgetPath()
  if not self._ActivityID or self._ActivityID <= 0 then
    return nil
  end
  local Config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MultiRewardActivityTable, self._ActivityID)
  local Path = Config and Config.BgWidgetPath
  if type(Path) ~= "string" or not Path:match("%S") then
    return nil
  end
  return Path
end

function s_CSM_MRA_MultiRewardActivityUISystem:GetDynamicSlotWidgetInfo()
  return self:GetActivityID(), self:GetBackgroundWidgetPath()
end

function s_CSM_MRA_MultiRewardActivityUISystem:GetActivityData()
  if self._ActivityModule and self._ActivityID > 0 then
    return self._ActivityModule:GetActivityData(self._ActivityID)
  end
  return nil
end

function s_CSM_MRA_MultiRewardActivityUISystem:GetMultiRewardActivityData()
  if not self._MultiRewardActivityModule or not self._MultiRewardTargetID then
    return nil
  end
  local Data = self._MultiRewardActivityModule:GetMultiRewardActivityData(self._MultiRewardPlayType, self._MultiRewardTargetID)
  if Data and Data.ActivityID == self._ActivityID then
    return Data
  end
  return nil
end

function s_CSM_MRA_MultiRewardActivityUISystem:_UpdateMultiRewardActivityQuery(PreparedActivityData)
  self._MultiRewardPlayType = nil
  self._MultiRewardTargetID = nil
  if not self._MultiRewardActivityModule or self._ActivityID <= 0 then
    return
  end
  local Config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MultiRewardActivityTable, self._ActivityID)
  if not Config then
    return
  end
  for _, TargetID in ipairs(Config.Param or {}) do
    if TargetID > 0 then
      self._MultiRewardPlayType = Config.Type
      self._MultiRewardTargetID = TargetID
      if not PreparedActivityData then
        self._MultiRewardActivityModule:RequestMultiRewardActivityData(Config.Type, TargetID)
      end
      return
    end
  end
end

function s_CSM_MRA_MultiRewardActivityUISystem:_SetActivityID(ActivityID, SelectTaskID, PreparedActivityData)
  local NewActivityID = tonumber(ActivityID) or 0
  if NewActivityID < 0 then
    NewActivityID = 0
  end
  if self._ActivityMainUISystem then
    self._ActivityMainUISystem:CancelActivityWidgetOpen(self)
  end
  self._ActivityID = NewActivityID
  self:_UpdateMultiRewardActivityQuery(PreparedActivityData)
  if self._MultiRewardActivityModule then
    self._MultiRewardActivityModule:SetActivityID(NewActivityID, SelectTaskID, PreparedActivityData)
  end
  local WidgetName = self._WidgetName or self.ParentSubModule:GetActivityWidgetName()
  if NewActivityID <= 0 then
    self.ViewModel:CloseWidget(WidgetName)
    return
  end
  if not self._ActivityMainUISystem then
    return
  end
  local bManaged = self._ActivityMainUISystem:OpenActivityWidget("MultiRewardActivityUI", WidgetName, NewActivityID, self, function(bReady)
    if not bReady or self._ActivityID ~= NewActivityID or self._WidgetName ~= WidgetName then
      return
    end
    local Controller = self.ViewModel:GetWidgetLuaObject(WidgetName)
    if not Controller then
      return
    end
    Controller:UpdateInfo()
  end)
  if not bManaged then
    _SP.Logger.LogWarn("s_CSM_MRA_MultiRewardActivityUISystem:SetActivityID activity widget is not managed by ActivityUI_Main: %s", tostring(WidgetName))
  end
end

function s_CSM_MRA_MultiRewardActivityUISystem:ExecuteActivityJump()
  if self._ActivityMainUISystem and self._ActivityMainUISystem:IsActivityPageOperationBlocked() then
    return
  end
  self._ActivityModule:ExecuteActivityJump(self._ActivityID, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
end

return s_CSM_MRA_MultiRewardActivityUISystem
