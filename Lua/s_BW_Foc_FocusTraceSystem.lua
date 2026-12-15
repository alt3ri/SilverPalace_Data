local s_BW_Foc_FocusTraceSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local TraceStatus = {}
TraceStatus.__index = TraceStatus

function TraceStatus:New(Type)
  local obj = {
    TraceType = Type,
    TraceID = 0,
    TraceTransform = nil,
    TraceDistance = 0
  }
  setmetatable(obj, self)
  return obj
end

function TraceStatus:Set(Type, ID, Distance, Transform)
  self.TraceType = Type
  self.TraceDistance = Distance
  self.TraceTransform = Transform
  self.TraceID = ID
  return self.TraceID > 0
end

function TraceStatus:Reset()
  local bNeedReset = self.TraceID > 0
  self.TraceType = 0
  self.TraceID = -1
  self.TraceDistance = 0
  self.TraceTransform = nil
  return bNeedReset
end

function TraceStatus:IsActive()
  return self.TraceID > 0
end

function s_BW_Foc_FocusTraceSystem:SetDebugEnable(bEnable)
  self.bShowDebug = bEnable
end

function s_BW_Foc_FocusTraceSystem:OnConstruct()
  self.bShowDebug = false
  self.OnWorldStateEnterHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  self.OnWorldStateLeaveHandle = _SP.WorldStateSystem:RegisterOnWorldStateLeave(self, self.OnLeaveWorldState)
  self.bNeedCheckTrace = false
  self.FocusStatus = TraceStatus:New(self.SubModuleConfig.FocusConstantFireTraceResult.HumanFlow)
  self.InteractingObjectStatus = TraceStatus:New(self.SubModuleConfig.FocusConstantFireTraceResult.InteractingObject)
  self.CurrentFocusDistance = -1
end

function s_BW_Foc_FocusTraceSystem:OnInitialize(WaitingList)
  self.DefaultFocusDistance = self.ParentSubModule:FindFocusConstConfig("FocusDistance") or 500
  self.PreFocusDetectionRadius = self.ParentSubModule:FindFocusConstConfig("PreFocusDetectionRadius") or 30
  self.PostFocusDetectionRadius = self.ParentSubModule:FindFocusConstConfig("PostFocusDetectionRadius") or 50
  self.FocusDistanceMap = {}
  local EEBTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterEnterExitBattleTable)
  if nil == EEBTable then
    _SP.Logger.LogCfgError("C_CharacterEnterExitBattleTable", nil, nil, "s_BW_Foc_FocusTraceSystem:OnInitialize EEBTable is nil")
    return
  end
  for character_id, row in pairs(EEBTable) do
    self.FocusDistanceMap[character_id] = row.ObserveNPCDistance
  end
  self.AbsorbDistance = self.ParentSubModule:FindFocusConstConfig("AbsorbDistance") or 1000
  self.AbsorbRadius = self.ParentSubModule:FindFocusConstConfig("AbsorbRadius") or 200
  self.CaptureDistance = self.ParentSubModule:FindFocusConstConfig("CaptureDistance") or 1000
  self.ExposeModule = self:GetOtherSubModule("ExposeModule")
  if self.ExposeModule then
    self.ExposeSys = self.ExposeModule:GetSubModuleSystem("Expose")
  else
    _SP.Logger.LogError("s_BW_Foc_FocusTraceSystem:OnInitialize ExposeModule is nil")
  end
end

function s_BW_Foc_FocusTraceSystem:OnUnInitialize()
  _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnWorldStateEnterHandle)
  _SP.WorldStateSystem:UnRegisterOnWorldStateLeave(self.OnWorldStateLeaveHandle)
end

function s_BW_Foc_FocusTraceSystem:ResetAllTraceData()
  self.FocusStatus:Reset()
  self.InteractingObjectStatus:Reset()
end

function s_BW_Foc_FocusTraceSystem:NPCTrace(PriorityTraceNPCID)
  local CurrentCharacterInstID = self:GetOtherSubModule("RoleManager"):GetSubModuleSystem("CharacterOperatorSystem"):GetCurRoleID()
  local CurrentCharacterData = self:GetOtherSubModule("PlayerDetailDataModule"):GetCharacterData(CurrentCharacterInstID)
  if nil == CurrentCharacterData then
    return nil, nil
  end
  local observeDistance = self.FocusDistanceMap[CurrentCharacterData.character_id] or self.DefaultFocusDistance
  local npcEnterBattle = self:GetOtherSubModule("NPCEnterBattle")
  local configReader = npcEnterBattle and npcEnterBattle:GetSubModuleSystem("ConfigReader")
  if configReader then
    local characterConfig = configReader:GetCurrentCharacterEEBConfig()
    if characterConfig and nil ~= characterConfig.ObserveNPCDistance then
      observeDistance = characterConfig.ObserveNPCDistance
    end
  end
  local RetType, RetID, TargetTransform, Distance = UE.USPGameTraceSystem.LuaObserveNPCSphereTraceSingle(_SP.GetWorld(), PriorityTraceNPCID and self.PostFocusDetectionRadius or self.PreFocusDetectionRadius, observeDistance, 0, nil, nil, PriorityTraceNPCID, self.bShowDebug)
  if RetType ~= self.SubModuleConfig.FocusConstantFireTraceResult.None then
    if self.FocusStatus:Set(RetType, RetID, Distance, TargetTransform) then
      self.ExposeSys:OnHumanFlowFocusIn(self.FocusStatus.TraceID, self.FocusStatus.TraceDistance)
    end
    self.CurrentFocusDistance = Distance
    return RetType, RetID
  else
    if self.FocusStatus:IsActive() then
      self.FocusStatus:Reset()
    end
    return nil, nil
  end
end

function s_BW_Foc_FocusTraceSystem:ObserveTrace(DeltaTime)
  local RetType, RetID, TargetTransform, Distance = UE.USPGameTraceSystem.LuaFocusConstantFireTraceSingle(_SP.GetWorld(), self.SubModuleConfig.FocusConstantFireTraceResult.InteractingObject, self.AbsorbDistance, 0, nil, nil, self.bShowDebug)
  if RetType ~= self.SubModuleConfig.FocusConstantFireTraceResult.None then
    self.InteractingObjectStatus:Set(RetID, Distance, TargetTransform)
    self.CurrentFocusDistance = Distance
    return RetID
  else
    if self.InteractingObjectStatus:IsActive() then
      self.InteractingObjectStatus:Reset()
    end
    return nil
  end
end

function s_BW_Foc_FocusTraceSystem:CaptureTrace(DeltaTime)
  local RetType, RetID, TargetTransform, Distance = UE.USPGameTraceSystem.LuaFocusConstantFireTraceSingle(_SP.GetWorld(), self.SubModuleConfig.FocusConstantFireTraceResult.InteractingObject, self.CaptureDistance, 0, nil, nil, self.bShowDebug)
  if RetType ~= self.SubModuleConfig.FocusConstantFireTraceResult.None and RetID > 0 then
    if self.InteractingObjectStatus:Set(RetID, Distance, TargetTransform) then
    end
    self.CurrentFocusDistance = Distance
    return RetID
  else
    if self.InteractingObjectStatus:IsActive() then
      self.InteractingObjectStatus:Reset()
    end
    return nil
  end
end

function s_BW_Foc_FocusTraceSystem:OnEnterWorldState(FromWorldState, ToWorldState)
  if ToWorldState.EWS == UE.EWorldState.EWS_Focus then
    self.bNeedCheckTrace = true
  end
end

function s_BW_Foc_FocusTraceSystem:OnStartExposeAction()
  self.bNeedCheckTrace = false
end

function s_BW_Foc_FocusTraceSystem:OnLeaveWorldState(FromWorldState, ToWorldState)
  if FromWorldState.EWS == UE.EWorldState.EWS_Focus then
    if self.CurrentFocusType == self.SubModuleConfig.FocusConstantFireTraceResult.InteractingObject then
      self.ParentSubModule:OnInteractingObjectFocusOut(self.CurrentFocusID)
    elseif self.CurrentFocusType == self.SubModuleConfig.FocusConstantFireTraceResult.HumanFlow then
      self.ExposeSys:OnHumanFlowFocusOut(self.CurrentFocusID)
    end
    self.bNeedCheckTrace = false
    self.CurrentFocusType = -1
    self.CurrentFocusID = -1
    self.CurrentFocusDistance = -1
  end
end

function s_BW_Foc_FocusTraceSystem:InitFocusTrace()
  self.bNeedCheckTrace = false
  self.CurrentFocusType = -1
  self.CurrentFocusID = -1
  self.CurrentFocusDistance = -1
end

return s_BW_Foc_FocusTraceSystem
