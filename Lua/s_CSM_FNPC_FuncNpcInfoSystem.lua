local s_CSM_FNPC_FuncNpcInfoSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_FNPC_FuncNpcInfoSystem:OnConstruct()
  self.NPCInstanceIDToInfoData = {}
  self.IconWidgetCompIDToNPCInfo = {}
  self.NPCInfoCompIDToNPCInstanceID = {}
  self.PendingNPCByTaskID = {}
  self.PendingNPCList = {}
  self.FunctionTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_FuncNpcCommonFunctionTable)
  self.FunctionalNPCInfoTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_FunctionalNPCInfo)
  self.FunctionalNPCTable_P = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable)
  self.OnNPCInfoChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.NPCIconOverrideList = {}
  self.OnIconOverrideChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.bGloballyHidden = false
  self.SystemNameIndex = UE.ESPLESystemType.WorldRegionEditMode
  local NPCTypes = _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType
  self.GetNPCInfoDelegates = {}
  for _, v in pairs(NPCTypes) do
    self.GetNPCInfoDelegates[v] = _SP.DeclarationUtil.LuaDelegate()
  end
  self.GetTrackNPCInfoDelegates = {}
  for _, v in pairs(NPCTypes) do
    self.GetTrackNPCInfoDelegates[v] = _SP.DeclarationUtil.LuaDelegate()
  end
end

function s_CSM_FNPC_FuncNpcInfoSystem:OnInitialize()
  self.FuncNpcCommonFunctionSystem = self:GetSubModuleOtherSystem("FuncNpcCommonFunctionSystem")
  self.TaskSubModule = _SP.ModuleManager:GetSubModule("GameTaskSystem")
  if not self.TaskSubModule then
    _SP.Logger.LogWarn("s_CSM_FNPC_FuncNpcInfoSystem:OnInitialize Error!!! TaskSubModule is nil!")
    return
  end
  self.TaskFinishedBindID = self.TaskSubModule:RegisterTaskFinishedDelegate(self, self.OnPOITaskFinished)
  self.SystemStateObserver = self:GetOtherSubModule("SystemStateObserver")
  if self.SystemStateObserver then
    self.NPCInfoEnableHandle = self.SystemStateObserver:RegisterOnFunctionalStateChanged(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.NPCInfo, self, self.OnNPCInfoEnableStateChanged)
  end
end

function s_CSM_FNPC_FuncNpcInfoSystem:OnNPCInfoEnableStateChanged(bDisable)
  _SP.Logger.Log(string.format("s_CSM_FNPC_FuncNpcInfoSystem:OnNPCInfoEnableStateChanged, bDisable=%s", tostring(bDisable)))
  if self.bGloballyHidden == bDisable then
    return
  end
  self.bGloballyHidden = bDisable
  local SceneWidgetSubModule = self:GetOtherSubModule("SceneWidgetManager")
  if not SceneWidgetSubModule then
    _SP.Logger.LogError("s_CSM_FNPC_FuncNpcInfoSystem:OnNPCInfoEnableStateChanged, SceneWidgetSubModule is nil")
    return
  end
  for NPCInstanceID, InfoData in pairs(self.NPCInstanceIDToInfoData) do
    if InfoData.NPCInfoCompID then
      SceneWidgetSubModule:UpdateNPCIconWidgetVisibility(InfoData.NPCInfoCompID, not bDisable and not self:IsNPCIconHidden(NPCInstanceID))
    end
  end
end

function s_CSM_FNPC_FuncNpcInfoSystem:OnUnInitialize()
  self.IconWidgetCompIDToNPCInfo = nil
  self.FunctionTable = nil
  self.NPCInfoCompIDToNPCInstanceID = nil
  self.FunctionalNPCInfoTable = nil
  self.NPCInstanceIDToInfoData = nil
  self.SystemNameIndex = nil
  self.GetNPCInfoDelegates = nil
  self.GetTrackNPCInfoDelegates = nil
  self.OnNPCInfoChange = nil
  self.FuncNpcCommonFunctionSystem = nil
  self.FunctionalNPCTable_P = nil
  if self.TaskSubModule and self.TaskFinishedBindID then
    self.TaskSubModule:UnRegisterTaskFinishedDelegate(self.TaskFinishedBindID)
  end
  self.TaskFinishedBindID = nil
  self.PendingNPCByTaskID = nil
  self.PendingNPCList = nil
  if self.NPCInfoEnableHandle and self.SystemStateObserver then
    self.SystemStateObserver:UnRegisterOnFunctionalStateChanged(self.NPCInfoEnableHandle)
  end
  self.NPCInfoEnableHandle = nil
  self.SystemStateObserver = nil
  self.TaskSubModule = nil
  self.NPCIconOverrideList = nil
  self.OnIconOverrideChange = nil
end

function s_CSM_FNPC_FuncNpcInfoSystem:ShowNPCInfoUI(NPCInstance)
  if not NPCInstance then
    _SP.Logger.LogWarn("s_CSM_FNPC_FuncNpcInfoSystem:ShowNPCInfoUI, cant find NPCInstance")
    return
  end
  local NPCData_P = self.FunctionalNPCTable_P and self.FunctionalNPCTable_P[NPCInstance.ID]
  local POITaskID = NPCData_P and NPCData_P.POITaskID
  if POITaskID and POITaskID > 0 and self.TaskSubModule and not self.TaskSubModule:IsTaskFinished(_SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest, POITaskID) then
    self.PendingNPCByTaskID[POITaskID] = self.PendingNPCByTaskID[POITaskID] or {}
    self.PendingNPCByTaskID[POITaskID][NPCInstance.ID] = NPCInstance
    self.PendingNPCList[NPCInstance.ID] = true
    return
  end
  if not self:CheckPendingNPCInfo(NPCInstance.ID) then
    return
  end
  if self.NPCIconOverrideList[NPCInstance.ID] and self.NPCIconOverrideList[NPCInstance.ID].bHide then
    return
  end
  if self.NPCInstanceIDToInfoData[NPCInstance.ID] and self.NPCInstanceIDToInfoData[NPCInstance.ID].NPCInfoCompID then
    _SP.Logger.Log(string.format("s_CSM_FNPC_FuncNpcInfoSystem:ShowNPCInfoUI, Had InfoUI id = %d", NPCInstance.ID))
    return
  end
  local FuncData = self.FuncNpcCommonFunctionSystem.CurAllInstance[NPCInstance.ID] and self.FuncNpcCommonFunctionSystem.CurAllInstance[NPCInstance.ID].FunctionData
  if FuncData and FuncData.Type and FuncData.NPCInfoID and #FuncData.NPCInfoID > 0 then
    local CustomNPCTemplateData = {}
    CustomNPCTemplateData.CurState = 1
    self.GetNPCInfoDelegates[FuncData.Type]:ExecuteIfBind(NPCInstance.ID, CustomNPCTemplateData)
    if not CustomNPCTemplateData.CurState or not FuncData.NPCInfoID[CustomNPCTemplateData.CurState] then
      return
    end
    local NPCInfoID = FuncData.NPCInfoID[CustomNPCTemplateData.CurState]
    if not NPCInfoID or NPCInfoID <= 0 then
      return
    end
    self.NPCInstanceIDToInfoData[NPCInstance.ID] = {}
    self.NPCInstanceIDToInfoData[NPCInstance.ID].CurNPCInfoID = NPCInfoID
    self.NPCInstanceIDToInfoData[NPCInstance.ID].OnNPCInfoChange = _SP.DeclarationUtil.LuaDelegate()
    local SceneWidgetSubModule = self:GetOtherSubModule("SceneWidgetManager")
    if not SceneWidgetSubModule then
      _SP.Logger.LogError("s_CSM_FNPC_FuncNpcInfoSystem:ShowNPCInfoUI, SceneWidgetSubModule is nil")
      return
    end
    if NPCInstance.InteractingObjectHandle then
      local NPCInfoCompID = SceneWidgetSubModule:CreateSceneWidget(13, UE.ESPActorType.e_at_Interacting, NPCInstance.InteractingObjectHandle.InteractingObjectInstanceID)
      if not NPCInfoCompID or NPCInfoCompID <= 0 then
        self.NPCInstanceIDToInfoData[NPCInstance.ID] = nil
        return
      end
      self.NPCInfoCompIDToNPCInstanceID[NPCInfoCompID] = NPCInstance.ID
      self.NPCInstanceIDToInfoData[NPCInstance.ID].NPCInfoCompID = NPCInfoCompID
      if self.bGloballyHidden then
        SceneWidgetSubModule:UpdateNPCIconWidgetVisibility(NPCInfoCompID, false)
      end
    else
      _SP.Logger.LogWarn(string.format("s_CSM_FNPC_FuncNpcInfoSystem:ShowNPCInfoUI, InteractingObjectHandle is nil, NPCInstanceID=%s, NPCInfoID=%s", tostring(NPCInstance.ID), tostring(NPCInfoID)))
    end
  end
end

function s_CSM_FNPC_FuncNpcInfoSystem:CheckPendingNPCInfo(NPCInstanceID)
  if self.PendingNPCList[NPCInstanceID] == true then
    return false
  end
  local NPCData_P = self.FunctionalNPCTable_P and self.FunctionalNPCTable_P[NPCInstanceID]
  local POITaskID = NPCData_P and NPCData_P.POITaskID
  if POITaskID and POITaskID > 0 and self.TaskSubModule and not self.TaskSubModule:IsTaskFinished(_SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest, POITaskID) then
    self.PendingNPCByTaskID[POITaskID] = self.PendingNPCByTaskID[POITaskID] or {}
    self.PendingNPCByTaskID[POITaskID][NPCInstanceID] = true
    self.PendingNPCList[NPCInstanceID] = true
    return false
  end
  return true
end

function s_CSM_FNPC_FuncNpcInfoSystem:OnPOITaskFinished(TaskType, TaskID)
  if TaskType ~= _SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest then
    return
  end
  local pending = self.PendingNPCByTaskID and self.PendingNPCByTaskID[TaskID]
  if not pending then
    return
  end
  if not self.FuncNpcCommonFunctionSystem.CurAllInstance then
    return
  end
  self.PendingNPCByTaskID[TaskID] = nil
  for NPCInstanceID, _ in pairs(pending) do
    self.PendingNPCList[NPCInstanceID] = nil
    if self.FuncNpcCommonFunctionSystem.CurAllInstance[NPCInstanceID] and self.FuncNpcCommonFunctionSystem.CurAllInstance[NPCInstanceID].Instance and not self:IsNPCIconHidden(NPCInstanceID) then
      self:ShowNPCInfoUI(self.FuncNpcCommonFunctionSystem.CurAllInstance[NPCInstanceID].Instance)
      local FunctionalNPCSystem = self:GetSubModuleOtherSystem("FunctionalNPC")
      if FunctionalNPCSystem then
        FunctionalNPCSystem:RegisterNewNPCInfoToMap(NPCInstanceID)
      end
    end
  end
end

function s_CSM_FNPC_FuncNpcInfoSystem:_RefreshNPCMapTagByState(NPCInstanceID, OldNPCInfoID, NewNPCInfoID)
  local NewNPCInfo = NewNPCInfoID and self.FunctionalNPCInfoTable[NewNPCInfoID]
  if not NewNPCInfo then
    return
  end
  local FunctionalNPCSystem = self:GetSubModuleOtherSystem("FunctionalNPC")
  if not FunctionalNPCSystem then
    return
  end
  local OldNPCInfo = OldNPCInfoID and self.FunctionalNPCInfoTable[OldNPCInfoID]
  if not NewNPCInfo.TagType then
    if OldNPCInfo then
      FunctionalNPCSystem:RemoveNPCMapTag(NPCInstanceID, OldNPCInfo)
    end
  elseif not OldNPCInfo or not OldNPCInfo.TagType then
    FunctionalNPCSystem:RegisterNewNPCInfoToMap(NPCInstanceID)
  end
end

function s_CSM_FNPC_FuncNpcInfoSystem:NPCInfoStateChange(NPCInstanceID, NewState)
  local FuncData = self.FuncNpcCommonFunctionSystem.CurAllInstance[NPCInstanceID] and self.FuncNpcCommonFunctionSystem.CurAllInstance[NPCInstanceID].FunctionData
  if FuncData and FuncData.NPCInfoID and FuncData.NPCInfoID[NewState] then
    if not self.NPCInstanceIDToInfoData[NPCInstanceID] then
      if self:IsNPCIconHidden(NPCInstanceID) then
        return
      end
      if self.FuncNpcCommonFunctionSystem.CurAllInstance[NPCInstanceID] then
        self:ShowNPCInfoUI(self.FuncNpcCommonFunctionSystem.CurAllInstance[NPCInstanceID].Instance)
        self:_RefreshNPCMapTagByState(NPCInstanceID, nil, FuncData.NPCInfoID[NewState])
        self.OnNPCInfoChange:Broadcast(NPCInstanceID)
      end
      return
    end
    if self:IsNPCIconHidden(NPCInstanceID) then
      self.NPCInstanceIDToInfoData[NPCInstanceID].CurNPCInfoID = FuncData.NPCInfoID[NewState]
      return
    end
    local OldNPCInfoID = self.NPCInstanceIDToInfoData[NPCInstanceID].CurNPCInfoID
    if OldNPCInfoID ~= FuncData.NPCInfoID[NewState] then
      self.NPCInstanceIDToInfoData[NPCInstanceID].CurNPCInfoID = FuncData.NPCInfoID[NewState]
      self.NPCInstanceIDToInfoData[NPCInstanceID].OnNPCInfoChange:ExecuteIfBind(true)
      self.OnNPCInfoChange:Broadcast(NPCInstanceID)
    end
    self:_RefreshNPCMapTagByState(NPCInstanceID, OldNPCInfoID, FuncData.NPCInfoID[NewState])
  else
    self:DestroyNPCInfoUI(NPCInstanceID, true)
  end
end

function s_CSM_FNPC_FuncNpcInfoSystem:DestroyNPCInfoUI(NPCInstanceID, bForce)
  if self.NPCInstanceIDToInfoData[NPCInstanceID] then
    local SceneWidgetSubModule = self:GetOtherSubModule("SceneWidgetManager")
    if self.NPCInstanceIDToInfoData[NPCInstanceID].NPCInfoCompID then
      SceneWidgetSubModule:RequestDestroySceneWidget(self.NPCInstanceIDToInfoData[NPCInstanceID].NPCInfoCompID)
      local FunctionalNPCSystem = self:GetSubModuleOtherSystem("FunctionalNPC")
      if FunctionalNPCSystem then
        local NPCInfo = self.FunctionalNPCInfoTable[self.NPCInstanceIDToInfoData[NPCInstanceID].CurNPCInfoID]
        if NPCInfo and (not FunctionalNPCSystem:IsExist(NPCInstanceID) or bForce) then
          FunctionalNPCSystem:RemoveNPCMapTag(NPCInstanceID, NPCInfo)
        end
      end
      self.NPCInfoCompIDToNPCInstanceID[self.NPCInstanceIDToInfoData[NPCInstanceID].NPCInfoCompID] = nil
    end
    self.NPCInstanceIDToInfoData[NPCInstanceID] = nil
  end
end

function s_CSM_FNPC_FuncNpcInfoSystem:GetFunctionalNpcInstanceByWidgetCompID(SceneWidgetCompID)
  local NPCInstanceID = self.NPCInfoCompIDToNPCInstanceID[SceneWidgetCompID]
  if not NPCInstanceID then
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_FuncNpcInfoSystem:GetFunctionalNpcInstanceByWidgetCompID, NPCInfoCompIDToNPCInstanceID cant find id = %d", SceneWidgetCompID))
    return nil
  end
  if self.FuncNpcCommonFunctionSystem.CurAllInstance[NPCInstanceID] then
    return self.FuncNpcCommonFunctionSystem.CurAllInstance[NPCInstanceID].Instance
  end
  _SP.Logger.LogWarn(string.format("s_CSM_FNPC_FuncNpcInfoSystem:GetFunctionalNpcInstanceByWidgetCompID, NPCInfoCompIDToNPCInstanceID cant find id = %d", NPCInstanceID))
  return nil
end

function s_CSM_FNPC_FuncNpcInfoSystem:RegisterFunctionalNPCIconChange(SceneWidgetCompID, luaobject, callback, ...)
  local NPCInstanceID = self.NPCInfoCompIDToNPCInstanceID[SceneWidgetCompID]
  if not NPCInstanceID then
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_FuncNpcInfoSystem:RegisterFunctionalNPCIconChange, NPCInfoCompIDToNPCInstanceID cant find id = %d", SceneWidgetCompID))
    return
  end
  if self.NPCInstanceIDToInfoData[NPCInstanceID] then
    self.NPCInstanceIDToInfoData[NPCInstanceID].OnNPCInfoChange:Bind(luaobject, callback, ...)
  end
end

function s_CSM_FNPC_FuncNpcInfoSystem:UnregisterFunctionalNPCIconChange(SceneWidgetCompID)
  local NPCInstanceID = self.NPCInfoCompIDToNPCInstanceID[SceneWidgetCompID]
  if nil == NPCInstanceID then
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_FuncNpcInfoSystem:UnregisterFunctionalNPCIconChange, NPCInfoCompIDToNPCInstanceID cant find id = %d", SceneWidgetCompID))
    return
  end
  if self.NPCInstanceIDToInfoData[NPCInstanceID] then
    self.NPCInstanceIDToInfoData[NPCInstanceID].OnNPCInfoChange:UnBind()
  end
end

function s_CSM_FNPC_FuncNpcInfoSystem:GetFunctionalNPCIconInfoByComponentID(SceneWidgetCompID)
  local NPCInstanceID = self.NPCInfoCompIDToNPCInstanceID[SceneWidgetCompID]
  if not NPCInstanceID then
    _SP.Logger.LogWarn(string.format("s_CSM_FNPC_FuncNpcInfoSystem:GetFunctionalNPCIconInfoByComponentID, NPCInfoCompIDToNPCInstanceID cant find id = %d", SceneWidgetCompID))
    return nil
  end
  return self:GetFunctionalNPCIconInfoByNPCInstanceID(NPCInstanceID)
end

function s_CSM_FNPC_FuncNpcInfoSystem:GetFunctionalNPCIconInfoByNPCInstanceID(NPCInstanceID)
  if not self:CheckPendingNPCInfo(NPCInstanceID) then
    return
  end
  if self.NPCInstanceIDToInfoData[NPCInstanceID] then
    return self.FunctionalNPCInfoTable[self.NPCInstanceIDToInfoData[NPCInstanceID].CurNPCInfoID]
  else
    local FuncData = self.FuncNpcCommonFunctionSystem.CommonFunctionData[NPCInstanceID]
    if FuncData and FuncData.Type and FuncData.NPCInfoID and #FuncData.NPCInfoID > 0 then
      local CustomNPCTemplateData = {}
      CustomNPCTemplateData.CurState = 1
      self.GetNPCInfoDelegates[FuncData.Type]:ExecuteIfBind(NPCInstanceID, CustomNPCTemplateData)
      if not CustomNPCTemplateData.CurState or not FuncData.NPCInfoID[CustomNPCTemplateData.CurState] then
        return
      end
      return self.FunctionalNPCInfoTable[FuncData.NPCInfoID[CustomNPCTemplateData.CurState]]
    end
  end
  return nil
end

function s_CSM_FNPC_FuncNpcInfoSystem:GetFunctionalNPCTrackIconInfoByNPCInstanceID(NPCInstanceID)
  if not self:CheckPendingNPCInfo(NPCInstanceID) then
    return
  end
  if self.NPCInstanceIDToInfoData[NPCInstanceID] then
    return self.FunctionalNPCInfoTable[self.NPCInstanceIDToInfoData[NPCInstanceID].CurNPCInfoID]
  else
    local FuncData = self.FuncNpcCommonFunctionSystem.CommonFunctionData[NPCInstanceID]
    if FuncData and FuncData.Type and FuncData.NPCInfoID and #FuncData.NPCInfoID > 0 then
      local CustomNPCTemplateData = {}
      CustomNPCTemplateData.CurState = 1
      self.GetTrackNPCInfoDelegates[FuncData.Type]:ExecuteIfBind(NPCInstanceID, CustomNPCTemplateData)
      if not CustomNPCTemplateData.CurState or not FuncData.NPCInfoID[CustomNPCTemplateData.CurState] then
        return self:GetFunctionalNPCIconInfoByNPCInstanceID(NPCInstanceID)
      end
      return self.FunctionalNPCInfoTable[FuncData.NPCInfoID[CustomNPCTemplateData.CurState]]
    end
  end
  return nil
end

function s_CSM_FNPC_FuncNpcInfoSystem:RegisterGetNPCInfoDelegates(NPCType, luaobject, callback, ...)
  self.GetNPCInfoDelegates[NPCType]:Bind(luaobject, callback, ...)
end

function s_CSM_FNPC_FuncNpcInfoSystem:UnregisterGetNPCInfoDelegates(NPCType)
  self.GetNPCInfoDelegates[NPCType]:UnBind()
end

function s_CSM_FNPC_FuncNpcInfoSystem:RegisterGetTrackNPCInfoDelegates(NPCType, luaobject, callback, ...)
  self.GetTrackNPCInfoDelegates[NPCType]:Bind(luaobject, callback, ...)
end

function s_CSM_FNPC_FuncNpcInfoSystem:UnregisterGetTrackNPCInfoDelegates(NPCType)
  self.GetTrackNPCInfoDelegates[NPCType]:UnBind()
end

function s_CSM_FNPC_FuncNpcInfoSystem:SetNPCIconOverride(NPCInstanceID, IconType, bHide)
  local existing = self.NPCIconOverrideList[NPCInstanceID]
  local HideCount = existing and existing.HideCount or 0
  if bHide then
    HideCount = HideCount + 1
  elseif HideCount > 0 then
    HideCount = HideCount - 1
  end
  local bNowHidden = HideCount > 0
  if existing and existing.IconType == IconType and existing.bHide == bNowHidden then
    existing.HideCount = HideCount
    return
  end
  if existing then
    existing.IconType = IconType
    existing.HideCount = HideCount
    existing.bHide = bNowHidden
  else
    self.NPCIconOverrideList[NPCInstanceID] = {
      IconType = IconType,
      bHide = bNowHidden,
      HideCount = HideCount
    }
  end
  if self.NPCInstanceIDToInfoData[NPCInstanceID] then
    local SceneWidgetSubModule = self:GetOtherSubModule("SceneWidgetManager")
    if SceneWidgetSubModule then
      SceneWidgetSubModule:UpdateNPCIconWidgetVisibility(self.NPCInstanceIDToInfoData[NPCInstanceID].NPCInfoCompID, not self.bGloballyHidden and not bNowHidden)
      local FunctionalNPCSystem = self:GetSubModuleOtherSystem("FunctionalNPC")
      if FunctionalNPCSystem and bNowHidden then
        local NPCInfo = self.FunctionalNPCInfoTable[self.NPCInstanceIDToInfoData[NPCInstanceID].CurNPCInfoID]
        if NPCInfo then
          FunctionalNPCSystem:RemoveNPCMapTag(NPCInstanceID, NPCInfo)
        end
      end
    else
      _SP.Logger.LogError("s_CSM_FNPC_FuncNpcInfoSystem:SetNPCIconOverride, SceneWidgetSubModule is nil")
    end
    if IconType then
      self.NPCInstanceIDToInfoData[NPCInstanceID].OnNPCInfoChange:ExecuteIfBind(true)
    end
  end
  self.OnIconOverrideChange:Broadcast(NPCInstanceID)
end

function s_CSM_FNPC_FuncNpcInfoSystem:RemoveNPCIconOverride(NPCInstanceID)
  local Override = self.NPCIconOverrideList[NPCInstanceID]
  if not Override then
    return
  end
  if Override.HideCount and Override.HideCount > 1 then
    Override.HideCount = Override.HideCount - 1
    Override.bHide = true
    return
  end
  local wasHidden = Override.bHide
  self.NPCIconOverrideList[NPCInstanceID] = nil
  if wasHidden then
    if self.NPCInstanceIDToInfoData[NPCInstanceID] and self.NPCInstanceIDToInfoData[NPCInstanceID].NPCInfoCompID then
      local SceneWidgetSubModule = self:GetOtherSubModule("SceneWidgetManager")
      if SceneWidgetSubModule then
        SceneWidgetSubModule:UpdateNPCIconWidgetVisibility(self.NPCInstanceIDToInfoData[NPCInstanceID].NPCInfoCompID, not self.bGloballyHidden)
      else
        _SP.Logger.LogError("s_CSM_FNPC_FuncNpcInfoSystem:RemoveNPCIconOverride, SceneWidgetSubModule is nil")
      end
    else
      local FuncData = self.FuncNpcCommonFunctionSystem.CurAllInstance[NPCInstanceID]
      if FuncData and FuncData.Instance then
        self:ShowNPCInfoUI(FuncData.Instance)
      end
    end
    local FunctionalNPCSystem = self:GetSubModuleOtherSystem("FunctionalNPC")
    if FunctionalNPCSystem then
      FunctionalNPCSystem:RegisterNewNPCInfoToMap(NPCInstanceID)
    end
  elseif self.NPCInstanceIDToInfoData[NPCInstanceID] then
    self.NPCInstanceIDToInfoData[NPCInstanceID].OnNPCInfoChange:ExecuteIfBind(true)
  end
  self.OnIconOverrideChange:Broadcast(NPCInstanceID)
end

function s_CSM_FNPC_FuncNpcInfoSystem:RemoveNPCIconOverrideAndChangeState(NPCInstanceID, TargetState)
  local Override = self.NPCIconOverrideList[NPCInstanceID]
  local bWasHidden = nil ~= Override and Override.bHide == true
  local bRemainedHidden = false
  if Override and Override.HideCount and Override.HideCount > 1 then
    Override.HideCount = Override.HideCount - 1
    Override.bHide = true
    bRemainedHidden = true
  else
    self.NPCIconOverrideList[NPCInstanceID] = nil
  end
  self:NPCInfoStateChange(NPCInstanceID, TargetState)
  if bRemainedHidden then
    return
  end
  if bWasHidden then
    local InfoData = self.NPCInstanceIDToInfoData[NPCInstanceID]
    if InfoData and InfoData.NPCInfoCompID then
      local SceneWidgetSubModule = self:GetOtherSubModule("SceneWidgetManager")
      if SceneWidgetSubModule then
        SceneWidgetSubModule:UpdateNPCIconWidgetVisibility(InfoData.NPCInfoCompID, not self.bGloballyHidden)
      else
        _SP.Logger.LogError("s_CSM_FNPC_FuncNpcInfoSystem:RemoveNPCIconOverrideAndChangeState, SceneWidgetSubModule is nil")
      end
    end
    local FunctionalNPCSystem = self:GetSubModuleOtherSystem("FunctionalNPC")
    if FunctionalNPCSystem then
      FunctionalNPCSystem:RegisterNewNPCInfoToMap(NPCInstanceID)
    end
  elseif nil ~= Override and self.NPCInstanceIDToInfoData[NPCInstanceID] then
    self.NPCInstanceIDToInfoData[NPCInstanceID].OnNPCInfoChange:ExecuteIfBind(true)
  end
  if nil ~= Override then
    self.OnIconOverrideChange:Broadcast(NPCInstanceID)
  end
end

function s_CSM_FNPC_FuncNpcInfoSystem:GetNPCIconOverride(NPCInstanceID)
  return self.NPCIconOverrideList[NPCInstanceID]
end

function s_CSM_FNPC_FuncNpcInfoSystem:IsNPCIconHidden(NPCInstanceID)
  local override = self.NPCIconOverrideList[NPCInstanceID]
  return override and override.bHide or false
end

return s_CSM_FNPC_FuncNpcInfoSystem
