local s_CSM_RP_InteractingResetBox = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_RP_InteractingResetBox:OnConstruct(WaitingList)
  self.ResetBoxSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPInteractingResetBoxSystem.StaticClass())
  self.DataTableLoadWaitingHandle = WaitingList:RegisterWaitingList("InteractingResetBox_DataTable")
  self.OnDataTableLoadedHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnInteractingResetBoxDataTableLoaded, self, self.OnDataTableLoaded)
  self.OnResetBoxOverlapHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnInteractingResetBoxOverlap, self, self.OnResetBoxOverlap)
  self.ResetBoxSystem:Initialize(self.ParentSubModule.SubModuleConfig.InteractingResetBoxDataTablePath)
end

function s_CSM_RP_InteractingResetBox:OnDataTableLoaded(LoadResult)
  if 1 ~= LoadResult then
    _SP.Logger.LogError("s_CSM_RP_InteractingResetBox:OnDataTableLoaded, failed to load interacting reset box data table")
  end
  self:ClearDataTableLoadWaiting()
end

function s_CSM_RP_InteractingResetBox:ClearDataTableLoadWaiting()
  if self.OnDataTableLoadedHandle ~= nil then
    _SP.CppEventCenter:UnRegisterCppEvent(self.OnDataTableLoadedHandle)
    self.OnDataTableLoadedHandle = nil
  end
  local WaitingHandle = self.DataTableLoadWaitingHandle
  self.DataTableLoadWaitingHandle = nil
  if nil ~= WaitingHandle then
    WaitingHandle:OnWaitingOver()
  end
end

function s_CSM_RP_InteractingResetBox:OnClear(WaitingList)
  self:ClearDataTableLoadWaiting()
end

function s_CSM_RP_InteractingResetBox:OnActive(WaitingList)
  local WorldRegionSubModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  if nil == WorldRegionSubModule then
    return
  end
  local CurrentMapID = WorldRegionSubModule:GetCurrentMapID()
  if nil == CurrentMapID or CurrentMapID <= 0 then
    return
  end
  self.ResetBoxSystem:LoadResetBoxes(CurrentMapID)
end

function s_CSM_RP_InteractingResetBox:OnUnInitialize()
  self:ClearDataTableLoadWaiting()
  if self.OnResetBoxOverlapHandle ~= nil then
    _SP.CppEventCenter:UnRegisterCppEvent(self.OnResetBoxOverlapHandle)
    self.OnResetBoxOverlapHandle = nil
  end
  self.ResetBoxSystem:Deinitialize()
end

function s_CSM_RP_InteractingResetBox:OnResetBoxOverlap(InteractingObjectInstanceID)
  local InteractingObjectSubModule = self:GetOtherSubModule("InteractingObjectSubModule")
  if nil == InteractingObjectSubModule then
    _SP.Logger.LogWarn("s_CSM_RP_InteractingResetBox:OnResetBoxOverlap, InteractingObjectSubModule is nil, InstanceID : %s", tostring(InteractingObjectInstanceID))
    return
  end
  local ObjectLoaderSystem = InteractingObjectSubModule:GetSubModuleSystem("ObjectLoaderSystem")
  if nil == ObjectLoaderSystem then
    _SP.Logger.LogWarn("s_CSM_RP_InteractingResetBox:OnResetBoxOverlap, ObjectLoaderSystem is nil")
    return
  end
  local ObjectHandle = ObjectLoaderSystem:GetTargetObjectHandle(InteractingObjectInstanceID)
  if nil == ObjectHandle then
    _SP.Logger.LogWarn("s_CSM_RP_InteractingResetBox:OnResetBoxOverlap, ObjectHandle is nil, InstanceID : %s", tostring(InteractingObjectInstanceID))
    return
  end
  InteractingObjectSubModule:ResetInteractingObject(InteractingObjectInstanceID, ObjectHandle.InteractingObjectTransform, false, UE.EInteractingObjectResetReason.OutOfResetBox)
end

function s_CSM_RP_InteractingResetBox:SetDebugEnable(bEnable)
end

return s_CSM_RP_InteractingResetBox
