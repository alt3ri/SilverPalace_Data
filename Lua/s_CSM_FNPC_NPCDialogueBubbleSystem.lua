local s_CSM_FNPC_NPCDialogueBubbleSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local BUBBLE_MODE_STATELESS = "Stateless"
local BUBBLE_MODE_STATE_GATED = "StateGated"

function s_CSM_FNPC_NPCDialogueBubbleSystem:OnConstruct()
  self.BubbleConfigList = {}
  self.FunctionTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_FuncNpcCommonFunctionTable)
  self.RegisteredNPCList = {}
  self.CurShowBubbleList = {}
  self.CharacterLoc = {}
  self.SceneWidgetSubModule = nil
  self.bGloballyHidden = false
end

function s_CSM_FNPC_NPCDialogueBubbleSystem:SetGloballyHidden(bSet)
  _SP.Logger.Log(string.format("s_CSM_FNPC_NPCDialogueBubbleSystem:SetGloballyHidden %s", tostring(bSet)))
  if self.bGloballyHidden == bSet then
    return
  end
  self.bGloballyHidden = bSet
  if bSet then
    local SceneWidgetSubModule = self:GetSceneWidgetSubModule()
    for InstanceID, RegisterData in pairs(self.RegisteredNPCList) do
      local CurShow = self.CurShowBubbleList[InstanceID]
      if CurShow and SceneWidgetSubModule and CurShow.WidgetCompID and CurShow.WidgetCompID > 0 then
        SceneWidgetSubModule:RequestDestroySceneWidget(CurShow.WidgetCompID)
      end
      self.CurShowBubbleList[InstanceID] = nil
      RegisterData.WidgetCompID = 0
    end
  end
end

function s_CSM_FNPC_NPCDialogueBubbleSystem:OnInitialize()
  self.WorldRegionModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  self.RoleManagerSubModule = _SP.ModuleManager.CurrentModule:GetSubModule("RoleManager")
  local IsNetMode = _SP.NetWork:IsNetMode()
  self.IsNetMode = IsNetMode
  if IsNetMode and self.WorldRegionModule ~= nil then
    self.OnCharacterTransformUpdateHandle = self.WorldRegionModule:RegisterCharacterTransformUpdate(self, self.OnCharacterTransformUpdate)
  end
  self.SystemStateObserver = self:GetOtherSubModule("SystemStateObserver")
  if self.SystemStateObserver then
    self.NPCBubbleEnableHandle = self.SystemStateObserver:RegisterOnFunctionalStateChanged(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.NPCBubble, self, self.OnNPCBubbleEnableStateChanged)
  end
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function s_CSM_FNPC_NPCDialogueBubbleSystem:OnNPCBubbleEnableStateChanged(bDisable)
  _SP.Logger.Log(string.format("s_CSM_FNPC_NPCDialogueBubbleSystem:OnNPCBubbleEnableStateChanged %s", tostring(bDisable)))
  self:SetGloballyHidden(bDisable)
end

function s_CSM_FNPC_NPCDialogueBubbleSystem:OnUnInitialize()
  if self.OnCharacterTransformUpdateHandle ~= nil and nil ~= self.WorldRegionModule then
    self.WorldRegionModule:UnregisterCharacterTransformUpdate(self.OnCharacterTransformUpdateHandle)
  end
  self.OnCharacterTransformUpdateHandle = nil
  if self.NPCBubbleEnableHandle and self.SystemStateObserver then
    self.SystemStateObserver:UnRegisterOnFunctionalStateChanged(self.NPCBubbleEnableHandle)
    self.NPCBubbleEnableHandle = nil
    self.SystemStateObserver = nil
  end
  _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
  self.CoreTickHandle = nil
  self.FunctionTable = nil
end

function s_CSM_FNPC_NPCDialogueBubbleSystem:OnCharacterTransformUpdate(InTransform)
  if self.bGloballyHidden then
    return
  end
  if self:GetSceneWidgetSubModule() == false then
    return
  end
  local CharacterTransform = InTransform or self.RoleManagerSubModule:GetCharacterTransform()
  if CharacterTransform and CharacterTransform.Translation then
    self.CharacterLoc.x = CharacterTransform.Translation.X
    self.CharacterLoc.y = CharacterTransform.Translation.Y
    self.CharacterLoc.z = CharacterTransform.Translation.Z
  else
    local x, y, z = self.RoleManagerSubModule:GetCurrentCharacterLocation()
    self.CharacterLoc.x = x
    self.CharacterLoc.y = y
    self.CharacterLoc.z = z
  end
  for InstanceID, Data in pairs(self.RegisteredNPCList) do
    if self:CheckCanShowBubble(Data.Location, Data.Config[1].ShowDis) and self:CanShowAny(Data) then
      if self.CurShowBubbleList[InstanceID] == nil then
        local StartIdx = Data.Mode == BUBBLE_MODE_STATELESS and 1 or Data.ActiveIndices[1]
        self.CurShowBubbleList[InstanceID] = {}
        self.CurShowBubbleList[InstanceID].WidgetCompID = self.SceneWidgetSubModule:CreateSceneWidget(27, UE.ESPActorType.e_at_Interacting, InstanceID)
        self.CurShowBubbleList[InstanceID].CurrentShowIndex = StartIdx
        self.CurShowBubbleList[InstanceID].NextStepTime = self.RegisteredNPCList[InstanceID].Config[StartIdx].PlayTime
        self.RegisteredNPCList[InstanceID].WidgetCompID = self.CurShowBubbleList[InstanceID].WidgetCompID
        if 0 ~= self.RegisteredNPCList[InstanceID].Config[StartIdx].ShowZOffset then
          self.SceneWidgetSubModule:SetSceneWidgetLocation(self.RegisteredNPCList[InstanceID].WidgetCompID, 0, 0, self.RegisteredNPCList[InstanceID].Config[StartIdx].ShowZOffset)
        end
      end
    elseif self.CurShowBubbleList[InstanceID] ~= nil then
      self:ResetRegisterListByInstanceID(InstanceID)
    end
  end
end

function s_CSM_FNPC_NPCDialogueBubbleSystem:SetGlobalPause(bIsPause)
  self.bGlobalPaused = bIsPause
end

function s_CSM_FNPC_NPCDialogueBubbleSystem:OnCoreTick(DeltaTime)
  if self.bGlobalPaused then
    return
  end
  if self.bGloballyHidden then
    return
  end
  if not self.IsNetMode and self.RoleManagerSubModule ~= nil then
    self:OnCharacterTransformUpdate(self.RoleManagerSubModule:GetCharacterTransform())
  end
  if self:GetSceneWidgetSubModule() ~= false then
    for InstanceID, Data in pairs(self.CurShowBubbleList) do
      self.CurShowBubbleList[InstanceID].NextStepTime = self.CurShowBubbleList[InstanceID].NextStepTime - DeltaTime
      if self.CurShowBubbleList[InstanceID].NextStepTime < 0 then
        if Data.WidgetCompID > 0 then
          self.SceneWidgetSubModule:RequestDestroySceneWidget(Data.WidgetCompID)
          self.CurShowBubbleList[InstanceID].WidgetCompID = 0
          self.CurShowBubbleList[InstanceID].NextStepTime = self.RegisteredNPCList[InstanceID].Config[Data.CurrentShowIndex].NextPlayTime
        else
          self.CurShowBubbleList[InstanceID].WidgetCompID = self.SceneWidgetSubModule:CreateSceneWidget(27, UE.ESPActorType.e_at_Interacting, InstanceID)
          self.CurShowBubbleList[InstanceID].CurrentShowIndex = self:GetNextShowIndex(self.RegisteredNPCList[InstanceID], Data.CurrentShowIndex)
          self.CurShowBubbleList[InstanceID].NextStepTime = self.RegisteredNPCList[InstanceID].Config[self.CurShowBubbleList[InstanceID].CurrentShowIndex].PlayTime
          local CurrentShowIndex = self.CurShowBubbleList[InstanceID].CurrentShowIndex
          self.RegisteredNPCList[InstanceID].WidgetCompID = self.CurShowBubbleList[InstanceID].WidgetCompID
          if 0 ~= self.RegisteredNPCList[InstanceID].Config[CurrentShowIndex].ShowZOffset then
            self.SceneWidgetSubModule:SetSceneWidgetLocation(self.RegisteredNPCList[InstanceID].WidgetCompID, 0, 0, self.RegisteredNPCList[InstanceID].Config[CurrentShowIndex].ShowZOffset)
          end
        end
      end
    end
  end
end

function s_CSM_FNPC_NPCDialogueBubbleSystem:ComputeActiveIndices(RegisterData)
  if RegisterData.Mode == BUBBLE_MODE_STATELESS then
    return nil
  end
  local Indices = {}
  for i, BubbleData in ipairs(RegisterData.Config) do
    if BubbleData.TargetState == RegisterData.CurrentState then
      Indices[#Indices + 1] = i
    end
  end
  return Indices
end

function s_CSM_FNPC_NPCDialogueBubbleSystem:GetNextShowIndex(RegisterData, CurIdx)
  if RegisterData.Mode == BUBBLE_MODE_STATELESS then
    local Total = #RegisterData.Config
    if Total <= 0 then
      return 1
    end
    return Total < CurIdx + 1 and 1 or CurIdx + 1
  end
  local Indices = RegisterData.ActiveIndices
  if not Indices or 0 == #Indices then
    return CurIdx
  end
  for Pos, Idx in ipairs(Indices) do
    if Idx == CurIdx then
      return Pos == #Indices and Indices[1] or Indices[Pos + 1]
    end
  end
  return Indices[1]
end

function s_CSM_FNPC_NPCDialogueBubbleSystem:CanShowAny(RegisterData)
  if RegisterData.Mode == BUBBLE_MODE_STATELESS then
    return true
  end
  return RegisterData.ActiveIndices ~= nil and #RegisterData.ActiveIndices > 0
end

function s_CSM_FNPC_NPCDialogueBubbleSystem:RegisterBubble(NPCInstanceID, InteractingObjectInstanceID, Location, NPCCommonFuncData, CurState)
  if self.RegisteredNPCList[InteractingObjectInstanceID] ~= nil then
    return
  end
  if not self.BubbleConfigList[InteractingObjectInstanceID] and not self:GetBubbleConfig(NPCInstanceID, InteractingObjectInstanceID, NPCCommonFuncData) then
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_NPCDialogueBubbleSystem:RegisterBubble, ID %d  Config Is Error", NPCInstanceID))
    return
  end
  local NewRegisterObject = {}
  NewRegisterObject.Config = self.BubbleConfigList[InteractingObjectInstanceID]
  NewRegisterObject.Location = Location
  NewRegisterObject.WidgetCompID = 0
  local TargetState = NPCCommonFuncData.TargetState
  if not TargetState or 0 == #TargetState or 1 == #TargetState and -1 == TargetState[1] then
    NewRegisterObject.Mode = BUBBLE_MODE_STATELESS
  else
    NewRegisterObject.Mode = BUBBLE_MODE_STATE_GATED
  end
  NewRegisterObject.CurrentState = CurState
  NewRegisterObject.ActiveIndices = self:ComputeActiveIndices(NewRegisterObject)
  self.RegisteredNPCList[InteractingObjectInstanceID] = NewRegisterObject
  local x, y, z = self.RoleManagerSubModule:GetCurrentCharacterLocation()
  self.CharacterLoc.x = x
  self.CharacterLoc.y = y
  self.CharacterLoc.z = z
  if self:CheckCanShowBubble(Location, NewRegisterObject.Config[1].ShowDis) and self:CanShowAny(NewRegisterObject) then
    if not self:GetSceneWidgetSubModule() then
      return
    end
    if self.bGloballyHidden then
      return
    end
    local StartIdx = NewRegisterObject.Mode == BUBBLE_MODE_STATELESS and 1 or NewRegisterObject.ActiveIndices[1]
    NewRegisterObject.WidgetCompID = self.SceneWidgetSubModule:CreateSceneWidget(27, UE.ESPActorType.e_at_Interacting, InteractingObjectInstanceID)
    self.CurShowBubbleList[InteractingObjectInstanceID] = {}
    self.CurShowBubbleList[InteractingObjectInstanceID].WidgetCompID = NewRegisterObject.WidgetCompID
    self.CurShowBubbleList[InteractingObjectInstanceID].CurrentShowIndex = StartIdx
    self.CurShowBubbleList[InteractingObjectInstanceID].NextStepTime = NewRegisterObject.Config[StartIdx].PlayTime
    self.RegisteredNPCList[InteractingObjectInstanceID].WidgetCompID = self.CurShowBubbleList[InteractingObjectInstanceID].WidgetCompID
    if 0 ~= self.RegisteredNPCList[InteractingObjectInstanceID].Config[StartIdx].ShowZOffset then
      self.SceneWidgetSubModule:SetSceneWidgetLocation(self.RegisteredNPCList[InteractingObjectInstanceID].WidgetCompID, 0, 0, self.RegisteredNPCList[InteractingObjectInstanceID].Config[StartIdx].ShowZOffset)
    end
  end
end

function s_CSM_FNPC_NPCDialogueBubbleSystem:GetBubbleConfig(NPCInstanceID, InteractingObjectInstanceID, NPCCommonFuncData)
  if not (NPCCommonFuncData and NPCCommonFuncData.DialogueContentID and NPCCommonFuncData.PlayTime) or not NPCCommonFuncData.NextPlayTime then
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_NPCDialogueBubbleSystem:GetBubbleConfig, ID %d missing DialogueContentID/PlayTime/NextPlayTime", NPCInstanceID))
    return false
  end
  local DialogueLen = #NPCCommonFuncData.DialogueContentID
  if DialogueLen ~= #NPCCommonFuncData.PlayTime or DialogueLen ~= #NPCCommonFuncData.NextPlayTime then
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_NPCDialogueBubbleSystem:GetBubbleConfig, ID %d DialogueContentID/PlayTime/NextPlayTime length mismatch", NPCInstanceID))
    return false
  end
  local TargetState = NPCCommonFuncData.TargetState
  local TargetStateLen = TargetState and #TargetState or 0
  if TargetStateLen > 1 and TargetStateLen ~= DialogueLen then
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_NPCDialogueBubbleSystem:GetBubbleConfig, ID %d TargetState length %d mismatch DialogueContentID length %d", NPCInstanceID, TargetStateLen, DialogueLen))
    return false
  end
  self.BubbleConfigList[InteractingObjectInstanceID] = {}
  for Index, v in ipairs(NPCCommonFuncData.DialogueContentID) do
    local BubbleData = {}
    BubbleData.DialogueContentID = v
    if 0 == TargetStateLen then
      BubbleData.TargetState = -1
    elseif 1 == TargetStateLen then
      BubbleData.TargetState = TargetState[1]
    else
      BubbleData.TargetState = TargetState[Index]
    end
    BubbleData.PlayTime = NPCCommonFuncData.PlayTime[Index]
    BubbleData.NextPlayTime = NPCCommonFuncData.NextPlayTime[Index]
    BubbleData.ShowDis = NPCCommonFuncData.ShowDis
    BubbleData.ShowZOffset = NPCCommonFuncData.ShowZOffset
    self.BubbleConfigList[InteractingObjectInstanceID][#self.BubbleConfigList[InteractingObjectInstanceID] + 1] = BubbleData
  end
  if 0 == #self.BubbleConfigList[InteractingObjectInstanceID] then
    self.BubbleConfigList[InteractingObjectInstanceID] = nil
    return false
  end
  return true
end

function s_CSM_FNPC_NPCDialogueBubbleSystem:UnRegisterBubble(InteractingObjectInstanceID)
  self:ResetRegisterListByInstanceID(InteractingObjectInstanceID)
  self.RegisteredNPCList[InteractingObjectInstanceID] = nil
  self.BubbleConfigList[InteractingObjectInstanceID] = nil
end

function s_CSM_FNPC_NPCDialogueBubbleSystem:OnInteractingObjectStateChange(InteractingObjectInstanceID, CurrentState)
  local RegisterData = self.RegisteredNPCList[InteractingObjectInstanceID]
  if nil == RegisterData then
    return
  end
  if RegisterData.Mode == BUBBLE_MODE_STATELESS then
    return
  end
  RegisterData.CurrentState = CurrentState
  RegisterData.ActiveIndices = self:ComputeActiveIndices(RegisterData)
  if 0 == #RegisterData.ActiveIndices then
    self:ResetRegisterListByInstanceID(InteractingObjectInstanceID)
    return
  end
  local CurShow = self.CurShowBubbleList[InteractingObjectInstanceID]
  if nil == CurShow then
    return
  end
  if not self:GetSceneWidgetSubModule() then
    return
  end
  if CurShow.WidgetCompID and CurShow.WidgetCompID > 0 then
    self.SceneWidgetSubModule:RequestDestroySceneWidget(CurShow.WidgetCompID)
  end
  local NewIdx = RegisterData.ActiveIndices[1]
  CurShow.WidgetCompID = self.SceneWidgetSubModule:CreateSceneWidget(27, UE.ESPActorType.e_at_Interacting, InteractingObjectInstanceID)
  CurShow.CurrentShowIndex = NewIdx
  CurShow.NextStepTime = RegisterData.Config[NewIdx].PlayTime
  RegisterData.WidgetCompID = CurShow.WidgetCompID
  if 0 ~= RegisterData.Config[NewIdx].ShowZOffset then
    self.SceneWidgetSubModule:SetSceneWidgetLocation(CurShow.WidgetCompID, 0, 0, RegisterData.Config[NewIdx].ShowZOffset)
  end
end

function s_CSM_FNPC_NPCDialogueBubbleSystem:CheckCanShowBubble(Location, ShowDis)
  if self.CharacterLoc.x == nil or 0 == self.CharacterLoc.x then
    return false
  end
  local Dis = UE.UKismetMathLibrary.Vector_Distance2D(UE.FVector(Location.x, Location.y, Location.z), UE.FVector(self.CharacterLoc.x, self.CharacterLoc.y, self.CharacterLoc.z))
  return ShowDis >= Dis
end

function s_CSM_FNPC_NPCDialogueBubbleSystem:ResetRegisterListByInstanceID(InteractingObjectInstanceID)
  if self.RegisteredNPCList[InteractingObjectInstanceID] then
    if self:GetSceneWidgetSubModule() and self.CurShowBubbleList[InteractingObjectInstanceID] and self.CurShowBubbleList[InteractingObjectInstanceID].WidgetCompID > 0 then
      self.SceneWidgetSubModule:RequestDestroySceneWidget(self.CurShowBubbleList[InteractingObjectInstanceID].WidgetCompID)
    end
    self.CurShowBubbleList[InteractingObjectInstanceID] = nil
    self.RegisteredNPCList[InteractingObjectInstanceID].WidgetCompID = 0
  end
end

function s_CSM_FNPC_NPCDialogueBubbleSystem:GetSceneWidgetSubModule()
  if self.SceneWidgetSubModule == nil then
    self.SceneWidgetSubModule = self.ParentSubModule:GetOtherSubModule("SceneWidgetManager")
    if self.SceneWidgetSubModule == nil then
      _SP.Logger.Log("s_CSM_FNPC_NPCDialogueBubbleSystem:RegisterBubble, SceneWidgetSubModule is nil")
      return false
    end
  end
  return self.SceneWidgetSubModule
end

function s_CSM_FNPC_NPCDialogueBubbleSystem:GetBubbleContentByWidgetCompID(WidgetCompID)
  for k, v in pairs(self.CurShowBubbleList) do
    if v.WidgetCompID == WidgetCompID and self.RegisteredNPCList[k] then
      return self.RegisteredNPCList[k].Config[v.CurrentShowIndex].DialogueContentID
    end
  end
  return 0
end

return s_CSM_FNPC_NPCDialogueBubbleSystem
