local s_CSM_UIC_Countdown = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_UIC_Countdown:OnConstruct(waitingList)
  self.DelegateIDBase = 1
  self.CurActiveDelegateID = nil
  self.ControllerMap = {}
  self.ActiveDelegateIDStack = {}
  self.bShouldShowCountdown = false
  self.bCanOpenCountdown = false
end

function s_CSM_UIC_Countdown:OnInitialize(waitingList)
  self.CountTime_Lua = self.ViewModel:GetWidgetLuaObject("UMG_HUD_Countdown")
  self.ProxyHandle = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.HUD_Countdown,
    WidgetName = "UMG_HUD_Countdown"
  })
end

function s_CSM_UIC_Countdown:OnUnInitialize()
  for DelegateID, Controller in pairs(self.ControllerMap) do
    Controller:OnDestruct()
  end
  self.ControllerMap = {}
end

function s_CSM_UIC_Countdown:OnActive()
end

function s_CSM_UIC_Countdown:OnClear(waitingList)
end

function s_CSM_UIC_Countdown:OnSystemFunctionActive()
  if self.bShouldShowCountdown then
    self.ViewModel:OpenWidget("UMG_HUD_Countdown")
  end
  self.bCanOpenCountdown = true
  self.ProxyHandle:OnSystemFunctionActiveFinish()
end

function s_CSM_UIC_Countdown:OnSystemFunctionDeActive()
  self.ViewModel:CloseWidget("UMG_HUD_Countdown")
  self.bCanOpenCountdown = false
  self.ProxyHandle:OnSystemFunctionDeActiveFinish()
end

function s_CSM_UIC_Countdown:GetCountdownController(Tag, RedTime)
  local DelegateID = self.DelegateIDBase
  self.DelegateIDBase = self.DelegateIDBase + 1
  local Controller = _SP.MakeClass("Module/CommonSubModule/SubModule_UIController/Controller/Countdown/lt_UIC_Controller_Countdown").New(self, DelegateID, Tag, RedTime)
  self.ControllerMap[DelegateID] = Controller
  return Controller
end

function s_CSM_UIC_Countdown:SetTimeByDelegateID(DelegateID, Time)
  if self.CurActiveDelegateID ~= DelegateID or not DelegateID then
    return
  end
  local Controller = self.ControllerMap[DelegateID]
  if not Controller then
    return
  end
  self.CountTime_Lua:SetTime(Time)
  if Time <= Controller.RedTime then
    self.CountTime_Lua:TurnRed()
  else
    self.CountTime_Lua:TurnWhite()
  end
end

function s_CSM_UIC_Countdown:ActiveControllerByDelegateID(DelegateID)
  if self.CurActiveDelegateID == DelegateID or not DelegateID then
    return
  end
  local Controller = self.ControllerMap[DelegateID]
  if not Controller then
    return
  end
  _SP.Logger.Log("s_CSM_UIC_Countdown:ActiveController Tag is", tostring(Controller.Tag))
  self:RemoveDelegateIDFromStack(DelegateID)
  table.insert(self.ActiveDelegateIDStack, 1, DelegateID)
  self.CurActiveDelegateID = DelegateID
  self:SetTimeByDelegateID(DelegateID, Controller.Time or 0)
  self.bShouldShowCountdown = true
  if self.bCanOpenCountdown then
    self.ViewModel:OpenWidget("UMG_HUD_Countdown")
  end
end

function s_CSM_UIC_Countdown:DeActivateControllerByDelegateID(DelegateID)
  self:RemoveDelegateIDFromStack(DelegateID)
  if self.CurActiveDelegateID == DelegateID then
    self.CurActiveDelegateID = nil
    self:ActiveControllerByDelegateID(self.ActiveDelegateIDStack[1])
  end
  if 0 == #self.ActiveDelegateIDStack then
    self.bShouldShowCountdown = false
    self.ViewModel:CloseWidget("UMG_HUD_Countdown")
  end
  local Controller = self.ControllerMap[DelegateID]
  if Controller then
    _SP.Logger.Log("s_CSM_UIC_Countdown:DeActiveController Tag is", tostring(Controller.Tag))
  end
end

function s_CSM_UIC_Countdown:RemoveDelegateIDFromStack(DelegateID)
  local RemoveIndex
  for index, TempDelegateID in pairs(self.ActiveDelegateIDStack) do
    if TempDelegateID == DelegateID then
      RemoveIndex = index
      break
    end
  end
  if RemoveIndex then
    table.remove(self.ActiveDelegateIDStack, RemoveIndex)
  end
end

function s_CSM_UIC_Countdown:ReleaseControllerByDelegateID(DelegateID)
  local Controller = self.ControllerMap[DelegateID]
  if Controller then
    self:DeActivateControllerByDelegateID(DelegateID)
    Controller:OnDestruct()
    self.ControllerMap[DelegateID] = nil
  end
end

return s_CSM_UIC_Countdown
