local s_CSM_AC_AreaControlDebug = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local HandleTypeNameMap = {
  [1] = "Enable",
  [2] = "Disable"
}

function s_CSM_AC_AreaControlDebug:OnConstruct()
end

function s_CSM_AC_AreaControlDebug:OnInitialize()
  self.AreaControlSystem = self:GetSubModuleOtherSystem("AreaControl")
end

function s_CSM_AC_AreaControlDebug:OnUnInitialize()
end

function s_CSM_AC_AreaControlDebug:OnFastCoreTick(DeltaTime)
end

function s_CSM_AC_AreaControlDebug:ApplyPanelData()
end

function s_CSM_AC_AreaControlDebug:OnStartDebugClick(bEnableDebug)
  self.ParentSubModule:SetEnableDebug(bEnableDebug)
end

function s_CSM_AC_AreaControlDebug:FormatSystemParam(SystemParam)
  if not SystemParam then
    return ""
  end
  local Parts = {}
  for Key, Value in pairs(SystemParam) do
    if "SysFuncType" ~= Key then
      Parts[#Parts + 1] = string.format("%s=%s", tostring(Key), tostring(Value))
    end
  end
  if 0 == #Parts then
    return ""
  end
  return table.concat(Parts, ", ")
end

function s_CSM_AC_AreaControlDebug:GetRegionIDLineList()
  local SPSysController = self.AreaControlSystem.SPSystemFunctionController
  local CurrentInRegionIDMapKeyList = {}
  for InstanceID, _ in pairs(self.AreaControlSystem.CurrentInRegionIDMap) do
    CurrentInRegionIDMapKeyList[#CurrentInRegionIDMapKeyList + 1] = tostring(InstanceID)
  end
  table.sort(CurrentInRegionIDMapKeyList)
  local CurrentLoadedRegionIDList = SPSysController.CurrentLoadedSystemFunctionControllerData:ToTable()
  local CurrentDynamicRegionIDList = SPSysController.CurrentDynamicSystemFunctionControllerData:ToTable()
  local CurrentLoadedRegionIDStrList = {}
  local CurrentDynamicRegionIDStrList = {}
  for _, InstanceID in ipairs(CurrentLoadedRegionIDList) do
    CurrentLoadedRegionIDStrList[#CurrentLoadedRegionIDStrList + 1] = tostring(InstanceID)
  end
  for _, InstanceID in ipairs(CurrentDynamicRegionIDList) do
    CurrentDynamicRegionIDStrList[#CurrentDynamicRegionIDStrList + 1] = tostring(InstanceID)
  end
  table.sort(CurrentLoadedRegionIDStrList)
  table.sort(CurrentDynamicRegionIDStrList)
  return {
    string.format("CurrentInRegionIDs: [%s]          ", table.concat(CurrentInRegionIDMapKeyList, ", ")),
    string.format("CurrentLoadedRegionIDs: [%s]", table.concat(CurrentLoadedRegionIDStrList, ", ")),
    string.format("CurrentDynamicRegionIDs: [%s]", table.concat(CurrentDynamicRegionIDStrList, ", "))
  }
end

function s_CSM_AC_AreaControlDebug:UpdatePanelData()
  if not self.AreaControlSystem.SPSystemFunctionController then
    return
  end
  local FuncStackMap = self.AreaControlSystem.FuncStackMap
  local Lines = {}
  local bFirst = true
  local RegionIDLineList = self:GetRegionIDLineList()
  for _, Line in ipairs(RegionIDLineList) do
    Lines[#Lines + 1] = Line
  end
  Lines[#Lines + 1] = " "
  for FuncCateName, Stack in pairs(FuncStackMap) do
    if not bFirst then
      Lines[#Lines + 1] = ""
    end
    bFirst = false
    local FuncType = Stack[1] and Stack[1].SysFuncType or 0
    local ElemLines = {}
    local TopHandleName = "None"
    for Index, Elem in ipairs(Stack) do
      local HandleName = HandleTypeNameMap[Elem.HandleType] or tostring(Elem.HandleType)
      if 1 == Index then
        TopHandleName = HandleName
      end
      local ParamStr = self:FormatSystemParam(Elem.SystemParam)
      local WorkTag = 1 == Index and "(Work)" or ""
      local InstanceID = Elem.InstanceID
      local PersistID = self.AreaControlSystem.InstanceID2TaskPersistID[InstanceID]
      local PersistIDStr = PersistID and string.format(", PersistID=%s", tostring(PersistID)) or ""
      local bDyn = self.AreaControlSystem.SPSystemFunctionController:GetIsDynamicByInstanceID(InstanceID)
      local bDynStr = bDyn and "(Dyn)" or ""
      local Priority = self.AreaControlSystem.SPSystemFunctionController:GetInstanceOverlapPriority(InstanceID)
      local PriorityStr = Priority > 0 and string.format("Priority=%s", tostring(Priority)) or ""
      ElemLines[#ElemLines + 1] = string.format("-->InstanceID=%d%s, SystemName=%s(%d), %s, %s, Param={%s}%s%s", Elem.InstanceID, WorkTag, self.AreaControlSystem:GetSystemName(Elem.SysFuncType), Elem.SysFuncType, HandleName, PriorityStr, ParamStr, PersistIDStr, bDynStr)
    end
    local SystemString = string.format("%s(%d), CurState: %s", FuncCateName, FuncType, TopHandleName)
    Lines[#Lines + 1] = SystemString
    for _, ElemLine in ipairs(ElemLines) do
      Lines[#Lines + 1] = ElemLine
    end
  end
  local InfoStr = table.concat(Lines, "\n")
  self.TextFuncStackInfo[3] = InfoStr
  UE.UKismetSystemLibrary.PrintString(nil, InfoStr, true, false, UE.FLinearColor(0, 1, 0, 1), 1, "AreaControlDetail")
  self:ApplyPanelData()
end

return s_CSM_AC_AreaControlDebug
