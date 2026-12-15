local UIInputManager = {}
local UIInputBindingData = UE.FSPUIInputBindingData()

function UIInputManager:OnConstruct()
  _SP.UIManager.UIManager:SetDisableInput_Mobile(false)
end

function UIInputManager:OnInitialize()
end

function UIInputManager:OnUnInitialize()
end

function UIInputManager:InitConfig()
  local SPUIInputManager = self:GetUIInputManager()
  if not SPUIInputManager then
    return
  end
  local UIInputClickThrehold = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_UIInputConfig, "UIInputClickThrehold")) or 0.16
  self.HomeHoldThrehold = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_UIInputConfig, "HomeHoldThrehold")) or 0.64
  SPUIInputManager:SetSPUIInputClickThreshold(UIInputClickThrehold)
  local UIInputInitInterval = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_UIInputConfig, "UIInputInitInterval")) or 0.4
  local UIInputIntervalDecay = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_UIInputConfig, "UIInputIntervalDecay")) or 0.2
  local UIInputMinInterval = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_UIInputConfig, "UIInputMinInterval")) or 0.2
  SPUIInputManager:SetSPUIInputIntervalConfig(UIInputInitInterval, UIInputIntervalDecay, UIInputMinInterval)
  self.UIInputCloseWidgetCD = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_UIInputConfig, "UIInputCloseWidgetCD")) or 0.2
end

function UIInputManager:GetUIInputManager()
  if _SP.UIManager and _SP.UIManager.UIManager and _SP.UIManager.UIManager.SPUIInputManager then
    return _SP.UIManager.UIManager.SPUIInputManager
  end
end

function UIInputManager:IsAnyRawPhysicalKeyDown()
  local SPUIInputManager = self:GetUIInputManager()
  return nil ~= SPUIInputManager and SPUIInputManager:IsAnyRawPhysicalKeyDown() or false
end

function UIInputManager:GetRawPressedPhysicalKeyNames()
  local SPUIInputManager = self:GetUIInputManager()
  if not SPUIInputManager then
    return {}
  end
  local KeyNames = SPUIInputManager:GetRawPressedPhysicalKeyNames()
  return KeyNames and KeyNames:ToTable() or {}
end

function UIInputManager:MakeInputBindingData(InputBindingInfo)
  UIInputBindingData.LogicKey = _SP.DataManager.DataEnumTypeConfig.InputLogicKey[InputBindingInfo.LogicKey] or 0
  UIInputBindingData.InputAction = InputBindingInfo.InputAction or ""
  UIInputBindingData.Route = UE.ESPUIInputRoute.VM
  UIInputBindingData.TriggerType = InputBindingInfo.TriggerType or UE.ESPUIInputTriggerType.Click
  UIInputBindingData.HoldTime = InputBindingInfo.HoldTime or -1.0
  UIInputBindingData.Interval = InputBindingInfo.Interval or -1.0
  UIInputBindingData.bListenRawPhysicalKey = InputBindingInfo.bListenRawPhysicalKey or false
  UIInputBindingData.bCutOffInput = InputBindingInfo.bCutOffInput or false
  return UIInputBindingData
end

function UIInputManager:InitInputActionBindings(InputBindingList)
  local SPUIInputManager = self:GetUIInputManager()
  if not SPUIInputManager or not InputBindingList then
    return
  end
  local InputSystemSubModule = _SP.ModuleManager:GetSubModule("InputSystem")
  if not InputSystemSubModule then
    return
  end
  for _, InputBindingInfo in pairs(InputBindingList) do
    local InputAction = InputBindingInfo.InputAction
    if InputAction and "" ~= InputAction and not InputBindingInfo.LogicKey then
      local Rows = InputSystemSubModule:GetInputActionBindingRows(InputAction)
      if Rows then
        for _, Row in ipairs(Rows) do
          SPUIInputManager:InitInputActionInfo(InputAction, Row.LogicKey, Row.InputState)
        end
      end
    end
  end
end

function UIInputManager:RegisterUIInputBindingList(ControllerID, InputBindingList, bRegisterClose)
  local SPUIInputManager = self:GetUIInputManager()
  if not SPUIInputManager then
    return
  end
  if bRegisterClose then
    local MergedList = {}
    if InputBindingList then
      for _, InputBindingInfo in pairs(InputBindingList) do
        MergedList[#MergedList + 1] = InputBindingInfo
      end
    end
    MergedList[#MergedList + 1] = {
      LogicKey = "LK_Key_Escape",
      TriggerType = UE.ESPUIInputTriggerType.ClickAndHold,
      HoldTime = self.HomeHoldThrehold or 1
    }
    MergedList[#MergedList + 1] = {
      LogicKey = "LK_Gamepad_B",
      TriggerType = UE.ESPUIInputTriggerType.ClickAndHold,
      HoldTime = self.HomeHoldThrehold or 1
    }
    MergedList[#MergedList + 1] = {
      LogicKey = "LK_Key_Mouse1",
      TriggerType = UE.ESPUIInputTriggerType.Click
    }
    InputBindingList = MergedList
  end
  if not InputBindingList then
    return
  end
  if not (_SP.DataManager and _SP.DataManager.DataEnumTypeConfig) or not _SP.DataManager.DataEnumTypeConfig.InputLogicKey then
    return
  end
  self:InitInputActionBindings(InputBindingList)
  local Bindings = UE.TArray(UE.FSPUIInputBindingData())
  for _, InputBindingInfo in pairs(InputBindingList) do
    Bindings:Add(self:MakeInputBindingData(InputBindingInfo))
  end
  SPUIInputManager:RegisterUIInputBindingList(ControllerID, Bindings)
end

function UIInputManager:UnRegisterUIInputBindingList(ControllerID)
  local SPUIInputManager = self:GetUIInputManager()
  if not SPUIInputManager then
    return
  end
  SPUIInputManager:UnRegisterUIInputBindingList(ControllerID)
end

function UIInputManager:RegisterUIInputBinding(ControllerID, InputBindingInfo)
  local SPUIInputManager = self:GetUIInputManager()
  if not SPUIInputManager then
    return
  end
  if not (_SP.DataManager and _SP.DataManager.DataEnumTypeConfig) or not _SP.DataManager.DataEnumTypeConfig.InputLogicKey then
    return
  end
  self:InitInputActionBindings({InputBindingInfo})
  SPUIInputManager:RegisterUIInputBinding(ControllerID, self:MakeInputBindingData(InputBindingInfo))
end

function UIInputManager:UnRegisterUIInputBinding(ControllerID, LogicKey, InputAction)
  local SPUIInputManager = self:GetUIInputManager()
  if not SPUIInputManager then
    return
  end
  if not (_SP.DataManager and _SP.DataManager.DataEnumTypeConfig) or not _SP.DataManager.DataEnumTypeConfig.InputLogicKey then
    return
  end
  SPUIInputManager:UnRegisterUIInputBinding(ControllerID, _SP.DataManager.DataEnumTypeConfig.InputLogicKey[LogicKey] or 0, InputAction or "", UE.ESPUIInputRoute.VM)
end

function UIInputManager:OnCloseWidgetCoolDown(Source)
  self.CloseWidgetCoolDownEndTime = UE.USPFunctionLibrary.GetPlatformTime() + (self.UIInputCloseWidgetCD or 0.2)
  self.CloseWidgetCoolDownOwnerPress = nil
  _SP.UIManager:UILog("UIInputManager:OnCloseWidgetCoolDown Source : %s, CD : %s", tostring(Source), tostring(self.UIInputCloseWidgetCD))
end

local function ToMs(Seconds)
  return math.floor((Seconds or 0) * 1000 + 0.5)
end

function UIInputManager:LogCloseCoolDownBlock(Route, Target, Event, PressBeginTime)
  _SP.UIManager:UILog("[CloseCD] Block   Route=%-3s Target=%s Event=%s Remain=%dms", Route, tostring(Target), tostring(Event), ToMs(self.CloseWidgetCoolDownEndTime - PressBeginTime))
end

function UIInputManager:IsCloseWidgetInCoolDown(WidgetName)
  if not self.CloseWidgetCoolDownEndTime then
    return false
  end
  local Now = UE.USPFunctionLibrary.GetPlatformTime()
  if self.CloseWidgetCoolDownEndTime - Now <= 0 then
    return false
  end
  self:LogCloseCoolDownBlock("VM", WidgetName, "CloseKey", Now)
  return true
end

function UIInputManager:GetDispatchingGamepadBPressTime()
  local SPUIInputManager = self:GetUIInputManager()
  if not SPUIInputManager then
    _SP.Logger.LogError("UIInputManager:GetDispatchingGamepadBPressTime SPUIInputManager is nil")
    return nil
  end
  local DispatchingInput = SPUIInputManager:GetDispatchingInput()
  if nil == DispatchingInput or not DispatchingInput.bValid then
    return nil
  end
  if DispatchingInput.LogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B and tostring(DispatchingInput.PhysicalKeyName) ~= "Gamepad_FaceButton_Right" then
    return nil
  end
  return DispatchingInput.PressBeginTime
end

function UIInputManager:MarkGamepadBCloseRequest(Source)
  local PressBeginTime = self:GetDispatchingGamepadBPressTime()
  if nil == PressBeginTime then
    return
  end
  self.PendingGamepadBClosePress = PressBeginTime
  self.PendingGamepadBCloseTime = UE.USPFunctionLibrary.GetPlatformTime()
  _SP.UIManager:UILog("[CloseCD] Request Source=%s", tostring(Source))
end

function UIInputManager:TryStartCloseCoolDownOnWidgetClosed(WidgetName)
  local PressBeginTime = self:GetDispatchingGamepadBPressTime()
  local Cause = "Sync "
  local Now = UE.USPFunctionLibrary.GetPlatformTime()
  local CD = self.UIInputCloseWidgetCD or 0.2
  if nil == PressBeginTime and nil ~= self.PendingGamepadBClosePress then
    local ReqAgo = Now - (self.PendingGamepadBCloseTime or 0)
    if CD >= ReqAgo then
      PressBeginTime = self.PendingGamepadBClosePress
      Cause = "Async"
    else
      _SP.UIManager:UILog("[CloseCD] Expire  Widget=%s ReqAgo=%dms Window=%dms", tostring(WidgetName), ToMs(ReqAgo), ToMs(CD))
      self.PendingGamepadBClosePress = nil
      self.PendingGamepadBCloseTime = nil
    end
  end
  if nil == PressBeginTime then
    return false
  end
  self.CloseWidgetCoolDownEndTime = Now + CD
  self.CloseWidgetCoolDownOwnerPress = PressBeginTime
  _SP.UIManager:UILog("[CloseCD] Start   Cause=%s Widget=%s PressAgo=%dms CD=%dms", Cause, tostring(WidgetName), ToMs(Now - PressBeginTime), ToMs(CD))
  return true
end

function UIInputManager:IsDispatchingGamepadBInCoolDown(ControllerID, EventName)
  if not self.CloseWidgetCoolDownEndTime then
    return false
  end
  local PressBeginTime = self:GetDispatchingGamepadBPressTime()
  if nil == PressBeginTime then
    return false
  end
  local bSuppress = false
  if PressBeginTime == self.CloseCoolDownJudgedPress then
    bSuppress = self.bCloseCoolDownJudgedResult == true
  else
    bSuppress = PressBeginTime ~= self.CloseWidgetCoolDownOwnerPress and PressBeginTime < self.CloseWidgetCoolDownEndTime
    self.CloseCoolDownJudgedPress = PressBeginTime
    self.bCloseCoolDownJudgedResult = bSuppress
  end
  if bSuppress then
    self:LogCloseCoolDownBlock("Nav", "ControllerID:" .. tostring(ControllerID), EventName, PressBeginTime)
  end
  return bSuppress
end

return UIInputManager
