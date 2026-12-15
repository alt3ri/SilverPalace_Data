local s_CSM_UIM_UIManagerGMSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_UIM_UIManagerGMSystem:OnConstruct(waitingList)
  self.bInit = false
end

function s_CSM_UIM_UIManagerGMSystem:OnInitialize(waitingList)
end

function s_CSM_UIM_UIManagerGMSystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_UIM_UIManagerGMSystem:OnActive()
end

function s_CSM_UIM_UIManagerGMSystem:OnClear(waitingList)
end

function s_CSM_UIM_UIManagerGMSystem:OnUnInitialize()
end

function s_CSM_UIM_UIManagerGMSystem:InitGMDebugPanel()
  self.RegisterInfoShowType = 0
  self.InputLogicKeyConvertTable = {}
  for key, value in pairs(_SP.DataManager.DataEnumTypeConfig.InputLogicKey) do
    self.InputLogicKeyConvertTable[value] = key
  end
  self.TriggerTypeConvertTable = {
    [UE.ESPUIInputTriggerType.None] = "None",
    [UE.ESPUIInputTriggerType.Click] = "Click",
    [UE.ESPUIInputTriggerType.Hold] = "Hold",
    [UE.ESPUIInputTriggerType.Continuous] = "Continuous",
    [UE.ESPUIInputTriggerType.Interval] = "Interval",
    [UE.ESPUIInputTriggerType.ClickAndHold] = "ClickAndHold"
  }
  self.PhaseConvertTable = {
    [UE.ESPUIInputPhase.Began] = "Began",
    [UE.ESPUIInputPhase.Ongoing] = "Ongoing",
    [UE.ESPUIInputPhase.Reached] = "Reached",
    [UE.ESPUIInputPhase.Released] = "Released",
    [UE.ESPUIInputPhase.Cancelled] = "Cancelled"
  }
  self.UIInputRegisterInfo = {
    "UIInput",
    "RegisterInfo : ",
    "None"
  }
  self.UIInputConsumeInfo = {
    "UIInput",
    "InputConsumeInfo : ",
    "None"
  }
  self.InputExcuteResultInfo = {
    "UIInput",
    "InputExcuteResult : ",
    "None"
  }
  self.UIInputBlackWhiteListInfo = {
    "UIInput",
    "BlackWhiteList : ",
    "None"
  }
  self.bShowRegisterInfo = false
  self.bShowBlackWhiteListInfo = false
  self.bInit = true
end

function s_CSM_UIM_UIManagerGMSystem:UpdateGMInputResult(widgetName, InputKey, TriggerType, Phase)
  if not self.bInit then
    return
  end
  if not InputKey then
    return
  end
  if not self.InputLogicKeyConvertTable then
    return
  end
  self.InputExcuteResultInfo[3] = string.format("WidgetName : %s, InputKey : %s, TriggerType : %s, Phase : %s \n", widgetName, self.InputLogicKeyConvertTable[InputKey], self.TriggerTypeConvertTable[TriggerType] or tostring(TriggerType), self.PhaseConvertTable[Phase] or tostring(Phase))
end

function s_CSM_UIM_UIManagerGMSystem:ClearGMInputResult()
  self.InputExcuteResultInfo[3] = "None"
end

function s_CSM_UIM_UIManagerGMSystem:ShowInputRegisterInfo()
  if not _SP.UIManager.UIManager or not _SP.UIManager.UIManager.SPUIInputManager then
    return
  end
  self.bShowRegisterInfo = not self.bShowRegisterInfo
  if not self.bShowRegisterInfo then
    self.UIInputRegisterInfo = {
      "UIInput",
      "RegisterInfo : ",
      "None"
    }
  else
    self.RegisterInfoShowType = 0
    self.UIInputRegisterInfo[3] = self:GetInputRegisterInfoStr()
  end
end

function s_CSM_UIM_UIManagerGMSystem:ShowUserWidgetRegisterInfo(UserWidgetName)
  if not self.bShowRegisterInfo then
    return
  end
  self.UIInputRegisterInfo[3] = self:GetInputRegisterInfoStr(UserWidgetName)
  self.RegisterInfoShowType = 1
end

function s_CSM_UIM_UIManagerGMSystem:ShowLogicKeyRegisterInfo(LogicKey)
  if not self.bShowRegisterInfo then
    return
  end
  self.RegisterInfoShowType = 2
  self.UIInputRegisterInfo[3] = self:GetDetailRegisterInfoStr(LogicKey)
end

function s_CSM_UIM_UIManagerGMSystem:ShowInputActionRegisterInfo(ActionName)
  if not self.bShowRegisterInfo then
    return
  end
  self.RegisterInfoShowType = 3
  self.UIInputRegisterInfo[3] = self:GetDetailRegisterInfoStr(nil, ActionName)
end

function s_CSM_UIM_UIManagerGMSystem:UpdateInputRegisterInfo()
  if not self.bShowRegisterInfo then
    return
  end
  self.UIInputRegisterInfo[3] = self:GetInputRegisterInfoStr()
end

function s_CSM_UIM_UIManagerGMSystem:ShowBlackWhiteListInfo()
  if not _SP.UIManager.UIManager or not _SP.UIManager.UIManager.SPUIInputManager then
    return
  end
  self.bShowBlackWhiteListInfo = not self.bShowBlackWhiteListInfo
  if not self.bShowBlackWhiteListInfo then
    self.UIInputBlackWhiteListInfo[3] = "None"
    return
  end
  local inputManager = _SP.UIManager.UIManager.SPUIInputManager
  local result = "\n"
  result = result .. "DisableInputSources : " .. self:FormatNameSet(inputManager:GetDisableInputSources()) .. "\n"
  result = result .. "DisableLogicKeys : " .. self:FormatLogicKeySet(inputManager:GetDisableLogicKeys()) .. "\n"
  result = result .. "DisableInputActions : " .. self:FormatNameSet(inputManager:GetDisableInputActions()) .. "\n"
  result = result .. "WhiteListKeys : " .. self:FormatLogicKeySet(inputManager:GetInputWhiteListKeys()) .. "\n"
  result = result .. "WhiteListActions : " .. self:FormatNameSet(inputManager:GetInputWhiteListActions()) .. "\n"
  local fullExclusiveID = inputManager:GetFullExclusiveControllerID()
  result = result .. "FullExclusiveControllerID : " .. (fullExclusiveID >= 0 and tostring(fullExclusiveID) or "None") .. "\n"
  self.UIInputBlackWhiteListInfo[3] = result
end

function s_CSM_UIM_UIManagerGMSystem:FormatLogicKeySet(logicKeySet)
  local list = logicKeySet:ToTable() or {}
  if 0 == #list then
    return "None"
  end
  local strList = {}
  for i = 1, #list do
    strList[#strList + 1] = self.InputLogicKeyConvertTable[list[i]] or tostring(list[i])
  end
  return table.concat(strList, ", ")
end

function s_CSM_UIM_UIManagerGMSystem:FormatNameSet(nameSet)
  local list = nameSet:ToTable() or {}
  if 0 == #list then
    return "None"
  end
  local strList = {}
  for i = 1, #list do
    strList[#strList + 1] = tostring(list[i])
  end
  return table.concat(strList, ", ")
end

function s_CSM_UIM_UIManagerGMSystem:GetInputRegisterInfoStr(TargetUserWidgetName)
  local registerInfoList = _SP.UIManager.UIManager.SPUIInputManager:GetAllRegisterInfo():ToTable()
  local allResult = "\n"
  for UserWidgetID, RegisterInfo in pairs(registerInfoList) do
    local curRegisterResult = ""
    local controller = _SP.UIManager:FindControllerByID(UserWidgetID)
    if not controller then
      curRegisterResult = curRegisterResult .. string.format("UserWidgetID : %d is not valid!", UserWidgetID)
    elseif not TargetUserWidgetName or controller.WidgetName == TargetUserWidgetName then
      curRegisterResult = curRegisterResult .. "------------------------------------------------------------------" .. "\n"
      curRegisterResult = curRegisterResult .. string.format("UserWidgetID : %d, WidgetName : %s, \n", UserWidgetID, controller.WidgetName)
      curRegisterResult = curRegisterResult .. string.format("InputBindingList : \n")
      local curBindingInfo = ""
      local registerInfoList = RegisterInfo.InputBindingList:ToTable()
      for i = 1, #registerInfoList do
        local curRegisterInfo = registerInfoList[i]
        local curRegisterStr = ""
        local comboStr = "[" .. (self.TriggerTypeConvertTable[curRegisterInfo.TriggerType] or "Click") .. "]"
        if curRegisterInfo.HoldTime then
          comboStr = comboStr .. ", " .. string.format("HoldTime : %s", tostring(curRegisterInfo.HoldTime))
        end
        if curRegisterInfo.Interval then
          comboStr = comboStr .. ", " .. string.format("Interval : %s", tostring(curRegisterInfo.Interval))
        end
        curRegisterStr = "[ " .. string.format("InputLogicKey : %s, InputAction : %s, TriggerType : %s", self.InputLogicKeyConvertTable[curRegisterInfo.LogicKey], tostring(curRegisterInfo.InputAction), comboStr) .. " ]" .. "\n"
        curBindingInfo = curBindingInfo .. curRegisterStr
      end
      curRegisterResult = curRegisterResult .. curBindingInfo .. "\n"
      curRegisterResult = curRegisterResult .. "------------------------------------------------------------------" .. "\n"
    end
    if "" ~= curRegisterResult then
      allResult = allResult .. curRegisterResult .. "\n"
    end
  end
  return allResult
end

function s_CSM_UIM_UIManagerGMSystem:GetDetailRegisterInfoStr(TargetLogicKey, TargetActionName)
  if not TargetLogicKey and not TargetActionName then
    return
  end
  local registerInfoList = _SP.UIManager.UIManager.SPUIInputManager:GetAllRegisterInfo():ToTable()
  local allResult = "\n"
  if TargetLogicKey then
    allResult = allResult .. string.format("LogicKey : %s \n", TargetLogicKey)
  elseif TargetActionName then
    allResult = allResult .. string.format("ActionName : %s \n", TargetActionName)
  end
  for UserWidgetID, RegisterInfo in pairs(registerInfoList) do
    local curBindingInfo = ""
    local controller = _SP.UIManager:FindControllerByID(UserWidgetID)
    if not controller then
      curBindingInfo = curBindingInfo .. string.format("UserWidgetID : %d is not valid!", UserWidgetID)
    else
      local registerInfoList = RegisterInfo.InputBindingList:ToTable()
      for i = 1, #registerInfoList do
        local curRegisterInfo = registerInfoList[i]
        if TargetLogicKey and TargetLogicKey == self.InputLogicKeyConvertTable[curRegisterInfo.LogicKey] or TargetActionName and TargetActionName == curRegisterInfo.InputAction then
          local curRegisterStr = ""
          local comboStr = "[" .. (self.TriggerTypeConvertTable[curRegisterInfo.TriggerType] or "Click") .. "]"
          if curRegisterInfo.HoldTime then
            comboStr = comboStr .. ", " .. string.format("HoldTime : %s", tostring(curRegisterInfo.HoldTime))
          end
          if curRegisterInfo.Interval then
            comboStr = comboStr .. ", " .. string.format("Interval : %s", tostring(curRegisterInfo.Interval))
          end
          curRegisterStr = "[ " .. string.format("WidgetName : %s, TriggerType : %s", controller.WidgetName, comboStr) .. " ]" .. "\n"
          curBindingInfo = curBindingInfo .. curRegisterStr
        end
      end
      if "" ~= curBindingInfo then
        allResult = allResult .. curBindingInfo .. "\n"
      end
    end
  end
  return allResult
end

function s_CSM_UIM_UIManagerGMSystem:UpdateUIInputConsumeInfo(bPressed, InputConsumeInfo)
  if not self.bInit then
    return
  end
  if not self.InputLogicKeyConvertTable then
    return
  end
  local consumeRoute = 1 == InputConsumeInfo.Route and "VM" or "Navigation"
  local result = "\n"
  result = result .. string.format([[
PhysicsKey : %s 
 LogicKey : %s 
 InputAction : %s 
 OwnerControllerID : %d 
 Route : %s 
 TriggerType : %s
 ]], InputConsumeInfo.PhysicsKey.KeyName, self.InputLogicKeyConvertTable[InputConsumeInfo.LogicKey], tostring(InputConsumeInfo.InputAction), InputConsumeInfo.OwnerControllerID, consumeRoute, self.TriggerTypeConvertTable[InputConsumeInfo.TriggerType])
  result = result .. string.format([[
HoldTime : %f 
 TargetHoldTime : %f 
 HoldProgress : %f 
 CurrentInterval : %f 
 TargetInterval : %f 
 IntervalFireCount : %d 
]], InputConsumeInfo.HoldTime, InputConsumeInfo.TargetHoldTime, InputConsumeInfo.HoldProgress, InputConsumeInfo.CurrentInterval, InputConsumeInfo.TargetInterval, InputConsumeInfo.IntervalFireCount)
  result = result .. string.format([[
AxisValue : (%f , %f) 
 NavInputKey : %d 
 bHoldCompleted : %s]], InputConsumeInfo.AxisValue.X, InputConsumeInfo.AxisValue.Y, InputConsumeInfo.NavInputKey, tostring(InputConsumeInfo.bHoldCompleted))
  result = result .. string.format([[

 bCutOffInput : %s 
 PhysicalKeyName : %s 
 bIsRawPhysicalInput : %s 
 bIsKeyRepeat : %s]], tostring(InputConsumeInfo.bCutOffInput), tostring(InputConsumeInfo.PhysicalKeyName), tostring(InputConsumeInfo.bIsRawPhysicalInput), tostring(InputConsumeInfo.bIsKeyRepeat))
  local performWidgetList = InputConsumeInfo.TargetInputWidgets:ToTable() or {}
  local num = #performWidgetList
  if num > 0 then
    result = result .. "\n" .. "InputWidgets : "
    for i = 1, num do
      result = result .. performWidgetList[1]:GetName() .. "  "
    end
  end
  self.UIInputConsumeInfo[3] = result
end

return s_CSM_UIM_UIManagerGMSystem
