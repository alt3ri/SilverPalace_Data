local s_BW_NPCCrowd_Manager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_NPCCrowd_Manager:OnConstruct(WaitingList)
  self.OnEnterWorldStateHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  self.OnLeaveWorldStateHandle = _SP.WorldStateSystem:RegisterOnWorldStateLeave(self, self.OnLeaveWorldState)
  self.AssetsPreparedID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnNPCCrowdAssetsPrepared, self, self.CPPCallBack_OnAssetsPrepared)
  local NPCCrowdConfigPath = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_NPCCrowdConfig, "NPCCrowdConfigDAPath")
  local NPCCrowdManager = self:GetNPCCrowManager()
  if NPCCrowdManager then
    if WaitingList then
      self.WaitingListHandle = WaitingList:RegisterWaitingList("NPCCrowd_Manager")
    end
    self:GetNPCCrowManager():SetConfigPath(NPCCrowdConfigPath)
    self:GetNPCCrowManager():PrepareSystemAssets()
  end
end

function s_BW_NPCCrowd_Manager:OnInitialize(WaitingList)
  self:ClearScenarioPlayingState()
  local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
  if nil ~= ScenarioModule then
    self.ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
    if nil ~= self.ScenarioSys then
      self.OnScenarioWorldStateChangedID = self.ScenarioSys.MultiCastDelegate_OnScenarioWorldStateChanged:Register(self, self.OnScenarioWorldStateChanged)
    end
  end
  self.OnScaleLevelChangedBindID = _SP.DynamicScaleSystem:RegisterCurrentScaleLevelChangedDelegate(self, self.OnScaleLevelChanged)
  self:OnScaleLevelChanged()
  self.GroupDataID2RuntimeGroupID = {}
  self.CachedStaticStreamingList = {}
  self.DynamicInstances = {}
  self.DynamicGroups = {}
  self.GMCreatedGroups = {}
  self.bGMCreateUseDynamic = false
  self.bGMPersistentUseDynamic = false
  self.bGMCreateIgnoreGlobalVisible = false
  self.bGMPersistentIgnoreGlobalVisible = false
  self.bGMVisibleTrueUseDynamic = false
  self.bGMVisibleFalseUseDynamic = false
  self.InstanceSystem = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  if nil ~= self.InstanceSystem then
    self.SystemNameIndex = UE.ESPLESystemType.NPCCrowdEditMode
    self.InstanceStateChangedEventID = self.InstanceSystem:RegisterOnInstanceStateChangeEvent(self.SystemNameIndex, self, self.OnInstanceStateChanged)
    self.DynamicSystemNameIndex = UE.ESPLESystemType.NPCCrowdTemplateEditMode
    self.InstanceSystem:RegisterDynamicSystemNameIndex(self.DynamicSystemNameIndex)
    self.DynamicInstanceStateChangeBindID = self.InstanceSystem:RegisterOnDynamicInstanceStateChangeEvent(self, self.OnDynamicInstanceStateChange)
  end
  self.OnTaskPersistentCreateBindID = nil
  self.OnTaskPersistentDestroyBindID = nil
  local TaskModule = self.ParentSubModule.MainModule:GetSubModule("GameTaskSystem")
  if nil ~= TaskModule then
    local TaskInfoSystem = TaskModule:GetSubModuleSystem("TaskInfoSystem")
    if TaskInfoSystem then
      self.OnTaskPersistentCreateBindID = TaskInfoSystem.MultiCastDelegate_OnTaskPersistentCreate:Register(self, self.OnTaskPersistentCreate)
      self.OnTaskPersistentDestroyBindID = TaskInfoSystem.MultiCastDelegate_OnTaskPersistentDestroy:Register(self, self.OnTaskPersistentDestroy)
    end
  end
  self.SystemStateObserver = self:GetOtherSubModule("SystemStateObserver")
  if self.SystemStateObserver then
    self.NPCCrowdEnableHandle = self.SystemStateObserver:RegisterOnFunctionalStateChanged(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.NPCCrowd, self, self.OnNPCCrowdStateChanged)
  end
  self:GMAddDebugPanel()
end

function s_BW_NPCCrowd_Manager:ConvertTaskToInstanceID(Data)
  local InstanceIDStr = string.format("%s%02d%02d", math.floor(tonumber(Data.TaskID)), math.floor(tonumber(Data.TaskType)), math.floor(tonumber(Data.Index)))
  return math.floor(tonumber(InstanceIDStr))
end

function s_BW_NPCCrowd_Manager:GMAddDebugPanel()
  local InputData_NormalGroupID = {
    type = "input",
    hinttext = "GroupDataTableIDs, e.g. 1,2,3",
    width = 250,
    value = "1"
  }
  local CreateNormalGroupButton = {
    "NPCCrowd",
    "GM_CreateGroupByDataTable",
    self,
    self.GM_CreateGroupByDataTable,
    {InputData_NormalGroupID}
  }
  local BoxContent_CreateGroup = {
    "GM_CreateGroupByDataTable",
    "Create_UseDynamic",
    "Create_IgnoreGlobalVisible"
  }
  local ScrollBoxInfo_CreateGroup = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_CreateGroup
  }
  local InputData_DestroyNormalGroupID = {
    type = "input",
    hinttext = "GroupDataTableIDs, e.g. 1,2,3",
    width = 250,
    value = "1"
  }
  local DestroyNormalGroupButton = {
    "NPCCrowd",
    "GM_DestroyGroupByDataTableID",
    self,
    self.GM_DestroyGroupByDataTableID,
    {InputData_DestroyNormalGroupID}
  }
  local InputData_PersistentGroupID = {
    type = "input",
    hinttext = "GroupDataTableIDs, e.g. 1,2,3",
    width = 250,
    value = "1"
  }
  local RequestPersistentGroupButton = {
    "NPCCrowd",
    "GM_RequestPersistentGroup",
    self,
    self.GM_RequestPersistentGroup,
    {InputData_PersistentGroupID}
  }
  local BoxContent_PersistentGroup = {
    "GM_RequestPersistentGroup",
    "Persistent_UseDynamic",
    "Persistent_IgnoreGlobalVisible"
  }
  local ScrollBoxInfo_PersistentGroup = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_PersistentGroup
  }
  local InputData_PersistentGroupID_Hidden = {
    type = "input",
    hinttext = "GroupDataTableIDs, e.g. 1,2,3",
    width = 250,
    value = "1"
  }
  local RequestPersistentGroupHiddenButton = {
    "NPCCrowd",
    "GM_RequestPersistentGroup_Hidden",
    self,
    self.GM_RequestPersistentGroup_Hidden,
    {InputData_PersistentGroupID_Hidden}
  }
  local InputData_EndPersistentGroupID = {
    type = "input",
    hinttext = "GroupDataTableID",
    width = 250,
    value = "1"
  }
  local EndPersistentButton = {
    "NPCCrowd",
    "GM_EndPersistent",
    self,
    self.GM_EndPersistent,
    {InputData_EndPersistentGroupID}
  }
  local InputData_VisibleGroupID = {
    type = "input",
    hinttext = "GroupDataTableIDs, e.g. 1,2,3",
    width = 250,
    value = "1"
  }
  local SetVisibleButton = {
    "NPCCrowd",
    "GM_SetGroupVisible_True",
    self,
    self.GM_SetGroupVisible_True,
    {InputData_VisibleGroupID}
  }
  local BoxContent_VisibleTrue = {
    "GM_SetGroupVisible_True",
    "Visible_True_bDynamic"
  }
  local ScrollBoxInfo_VisibleTrue = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_VisibleTrue
  }
  local InputData_HiddenGroupID = {
    type = "input",
    hinttext = "GroupDataTableIDs, e.g. 1,2,3",
    width = 250,
    value = "1"
  }
  local SetHiddenButton = {
    "NPCCrowd",
    "GM_SetGroupVisible_False",
    self,
    self.GM_SetGroupVisible_False,
    {InputData_HiddenGroupID}
  }
  local BoxContent_VisibleFalse = {
    "GM_SetGroupVisible_False",
    "Visible_False_bDynamic"
  }
  local ScrollBoxInfo_VisibleFalse = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_VisibleFalse
  }
  local BoxContent_Minimap = {
    "GM_DrawMiniMap",
    "GM_HideMiniMap"
  }
  local ScrollBoxInfo_Minimap = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_Minimap
  }
  local InputData_MinimapScale = {
    type = "input",
    hinttext = "Scale (px/cm), e.g. 0.03",
    width = 300,
    value = "0.03"
  }
  local SetMinimapScaleButton = {
    "NPCCrowd",
    "GM_SetMinimapDrawScale",
    self,
    self.GM_SetMinimapDrawScale,
    {InputData_MinimapScale}
  }
  local BoxContent_Debug = {
    "GM_PrintDebugInfo",
    "GM_DestroyAllGMGroups"
  }
  local ScrollBoxInfo_Debug = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_Debug
  }
end

local function MakeGMKey(bUseDynamic, GroupDataTableID)
  return (bUseDynamic and "D_" or "S_") .. tostring(GroupDataTableID)
end

function s_BW_NPCCrowd_Manager:ParseGroupDataTableIDs(InputStr)
  local Input = tostring(InputStr or "")
  local GroupDataTableIDs = {}
  local SeenIDs = {}
  for RawToken in string.gmatch(Input .. ",", "(.-),") do
    local Token = string.match(RawToken, "^%s*(.-)%s*$")
    if "" == Token or string.match(Token, "^%d+$") == nil then
      return nil, RawToken
    end
    local GroupDataTableID = tonumber(Token)
    if nil == GroupDataTableID or GroupDataTableID <= 0 or GroupDataTableID > 2147483647 then
      return nil, Token
    end
    if not SeenIDs[GroupDataTableID] then
      SeenIDs[GroupDataTableID] = true
      GroupDataTableIDs[#GroupDataTableIDs + 1] = GroupDataTableID
    end
  end
  if 0 == #GroupDataTableIDs then
    return nil, Input
  end
  return GroupDataTableIDs, nil
end

function s_BW_NPCCrowd_Manager:OnGMCreateUseDynamicCheckbox(bChecked)
  self.bGMCreateUseDynamic = bChecked
  _SP.Logger.LogFormat("[NPCCrowd][GM] Create_UseDynamic = %s", tostring(bChecked))
end

function s_BW_NPCCrowd_Manager:OnGMPersistentUseDynamicCheckbox(bChecked)
  self.bGMPersistentUseDynamic = bChecked
  _SP.Logger.LogFormat("[NPCCrowd][GM] Persistent_UseDynamic = %s", tostring(bChecked))
end

function s_BW_NPCCrowd_Manager:OnGMCreateIgnoreGlobalVisibleCheckbox(bChecked)
  self.bGMCreateIgnoreGlobalVisible = bChecked
  _SP.Logger.LogFormat("[NPCCrowd][GM] Create_IgnoreGlobalVisible = %s", tostring(bChecked))
end

function s_BW_NPCCrowd_Manager:OnGMPersistentIgnoreGlobalVisibleCheckbox(bChecked)
  self.bGMPersistentIgnoreGlobalVisible = bChecked
  _SP.Logger.LogFormat("[NPCCrowd][GM] Persistent_IgnoreGlobalVisible = %s", tostring(bChecked))
end

function s_BW_NPCCrowd_Manager:OnGMGlobalVisibleCheckbox(bChecked)
  local Mgr = self:GetNPCCrowManager()
  if nil == Mgr then
    return
  end
  Mgr:SetGlobalVisible(true == bChecked)
  _SP.Logger.LogFormat("[NPCCrowd][GM] GlobalVisible = %s", tostring(bChecked))
end

function s_BW_NPCCrowd_Manager:OnGMVisibleTrueUseDynamicCheckbox(bChecked)
  self.bGMVisibleTrueUseDynamic = bChecked
  _SP.Logger.LogFormat("[NPCCrowd][GM] Visible_True_bDynamic = %s", tostring(bChecked))
end

function s_BW_NPCCrowd_Manager:OnGMVisibleFalseUseDynamicCheckbox(bChecked)
  self.bGMVisibleFalseUseDynamic = bChecked
  _SP.Logger.LogFormat("[NPCCrowd][GM] Visible_False_bDynamic = %s", tostring(bChecked))
end

function s_BW_NPCCrowd_Manager:GM_CreateGroupByDataTable(GroupDataTableIDStr)
  local GroupDataTableIDs, InvalidToken = self:ParseGroupDataTableIDs(GroupDataTableIDStr)
  if nil == GroupDataTableIDs then
    _SP.Logger.LogWarn(string.format("[NPCCrowd][GM] CreateGroupByDataTable invalid input: %s", tostring(InvalidToken)))
    return
  end
  for _, GroupDataTableID in ipairs(GroupDataTableIDs) do
    self:GM_CreateGroupByDataTableSingle(GroupDataTableID)
  end
end

function s_BW_NPCCrowd_Manager:GM_CreateGroupByDataTableSingle(GroupDataTableID)
  local bUseDynamic = self.bGMCreateUseDynamic == true
  local Key = MakeGMKey(bUseDynamic, GroupDataTableID)
  if self.GMCreatedGroups[Key] ~= nil then
    _SP.Logger.LogWarn(string.format("[NPCCrowd][GM] CreateGroupByDataTable: Key=%s already created (RuntimeGroupID=%d)", Key, self.GMCreatedGroups[Key]))
    return
  end
  local Mgr = self:GetNPCCrowManager()
  if nil == Mgr then
    return
  end
  local bIgnoreGlobalVisible = true == self.bGMCreateIgnoreGlobalVisible
  local RuntimeGroupID = Mgr:CreateGroupByDataTable(GroupDataTableID, bUseDynamic, bIgnoreGlobalVisible)
  if nil ~= RuntimeGroupID and RuntimeGroupID > 0 then
    self.GMCreatedGroups[Key] = RuntimeGroupID
    _SP.Logger.LogFormat("[NPCCrowd][GM] CreateGroupByDataTable success: Key=%s, RuntimeGroupID=%d, bIgnoreGlobalVisible=%s", Key, RuntimeGroupID, tostring(bIgnoreGlobalVisible))
  else
    _SP.Logger.LogWarn(string.format("[NPCCrowd][GM] CreateGroupByDataTable failed: Key=%s", Key))
  end
end

function s_BW_NPCCrowd_Manager:GM_DestroyGroupByDataTableID(GroupDataTableIDStr)
  local GroupDataTableIDs, InvalidToken = self:ParseGroupDataTableIDs(GroupDataTableIDStr)
  if nil == GroupDataTableIDs then
    _SP.Logger.LogWarn(string.format("[NPCCrowd][GM] DestroyGroupByDataTableID invalid input: %s", tostring(InvalidToken)))
    return
  end
  for _, GroupDataTableID in ipairs(GroupDataTableIDs) do
    self:GM_DestroyGroupByDataTableIDSingle(GroupDataTableID)
  end
end

function s_BW_NPCCrowd_Manager:GM_DestroyGroupByDataTableIDSingle(GroupDataTableID)
  local bUseDynamic = self.bGMCreateUseDynamic == true
  local Key = MakeGMKey(bUseDynamic, GroupDataTableID)
  local RuntimeGroupID = self.GMCreatedGroups[Key]
  if nil == RuntimeGroupID then
    _SP.Logger.LogWarn(string.format("[NPCCrowd][GM] DestroyGroupByDataTableID: Key=%s not in GM table", Key))
    return
  end
  local Mgr = self:GetNPCCrowManager()
  if nil == Mgr then
    return
  end
  Mgr:DestroyGroup(RuntimeGroupID)
  self.GMCreatedGroups[Key] = nil
  _SP.Logger.LogFormat("[NPCCrowd][GM] DestroyGroup: Key=%s, RuntimeGroupID=%d", Key, RuntimeGroupID)
end

function s_BW_NPCCrowd_Manager:GM_RequestPersistentGroup(GroupDataTableIDStr)
  self:GM_RequestPersistentGroupInternal(GroupDataTableIDStr, true)
end

function s_BW_NPCCrowd_Manager:GM_RequestPersistentGroup_Hidden(GroupDataTableIDStr)
  self:GM_RequestPersistentGroupInternal(GroupDataTableIDStr, false)
end

function s_BW_NPCCrowd_Manager:GM_RequestPersistentGroupInternal(GroupDataTableIDStr, bInitialVisible)
  local GroupDataTableIDs, InvalidToken = self:ParseGroupDataTableIDs(GroupDataTableIDStr)
  if nil == GroupDataTableIDs then
    _SP.Logger.LogWarn(string.format("[NPCCrowd][GM] RequestPersistentGroup invalid input: %s", tostring(InvalidToken)))
    return
  end
  for _, GroupDataTableID in ipairs(GroupDataTableIDs) do
    self:GM_RequestPersistentGroupSingle(GroupDataTableID, bInitialVisible)
  end
end

function s_BW_NPCCrowd_Manager:GM_RequestPersistentGroupSingle(GroupDataTableID, bInitialVisible)
  local Mgr = self:GetNPCCrowManager()
  if nil == Mgr then
    return
  end
  local bUseDynamic = self.bGMPersistentUseDynamic == true
  local Key = MakeGMKey(bUseDynamic, GroupDataTableID)
  local CapturedKey = Key
  local CapturedInitialVisible = bInitialVisible
  
  local function OnReady(GroupID, bAllSuccess)
    _SP.Logger.Log(string.format("[NPCCrowd][GM] PersistentGroup Ready: Key=%s bInitialVisible=%s | C++ args: GroupID=%s bAllSuccess=%s", CapturedKey, tostring(CapturedInitialVisible), tostring(GroupID), tostring(bAllSuccess)))
  end
  
  local bIgnoreGlobalVisible = true == self.bGMPersistentIgnoreGlobalVisible
  local RuntimeGroupID = Mgr:RequestPersistentGroup(GroupDataTableID, bInitialVisible, OnReady, bUseDynamic, bIgnoreGlobalVisible)
  if nil ~= RuntimeGroupID and RuntimeGroupID > 0 then
    self.GMCreatedGroups[Key] = RuntimeGroupID
    _SP.Logger.LogFormat("[NPCCrowd][GM] RequestPersistentGroup: Key=%s, RuntimeGroupID=%d, bInitialVisible=%s, bIgnoreGlobalVisible=%s", Key, RuntimeGroupID, tostring(bInitialVisible), tostring(bIgnoreGlobalVisible))
  else
    _SP.Logger.LogWarn(string.format("[NPCCrowd][GM] RequestPersistentGroup failed: Key=%s", Key))
  end
end

function s_BW_NPCCrowd_Manager:GM_EndPersistent(GroupDataTableIDStr)
  local GroupDataTableID = tonumber(GroupDataTableIDStr)
  if nil == GroupDataTableID then
    _SP.Logger.LogWarn(string.format("[NPCCrowd][GM] EndPersistent invalid id: %s", tostring(GroupDataTableIDStr)))
    return
  end
  local bUseDynamic = self.bGMPersistentUseDynamic == true
  local Key = MakeGMKey(bUseDynamic, GroupDataTableID)
  local RuntimeGroupID = self.GMCreatedGroups[Key]
  if nil == RuntimeGroupID then
    _SP.Logger.LogWarn(string.format("[NPCCrowd][GM] EndPersistent: Key=%s not in GM table", Key))
    return
  end
  local Mgr = self:GetNPCCrowManager()
  if nil == Mgr then
    return
  end
  Mgr:EndPersistent(RuntimeGroupID)
  _SP.Logger.LogFormat("[NPCCrowd][GM] EndPersistent: Key=%s, RuntimeGroupID=%d (Group \228\187\141\229\173\152\229\156\168\239\188\140\229\155\158\229\189\146 VisibilityChecker \232\163\129\229\137\170)", Key, RuntimeGroupID)
end

function s_BW_NPCCrowd_Manager:GM_SetGroupVisible_True(GroupDataTableIDStr)
  self:GM_SetGroupVisibleInternal(GroupDataTableIDStr, true)
end

function s_BW_NPCCrowd_Manager:GM_SetGroupVisible_False(GroupDataTableIDStr)
  self:GM_SetGroupVisibleInternal(GroupDataTableIDStr, false)
end

function s_BW_NPCCrowd_Manager:GM_SetGroupVisibleInternal(GroupDataTableIDStr, bVisible)
  local GroupDataTableIDs, InvalidToken = self:ParseGroupDataTableIDs(GroupDataTableIDStr)
  if nil == GroupDataTableIDs then
    _SP.Logger.LogWarn(string.format("[NPCCrowd][GM] SetGroupVisible invalid input: %s", tostring(InvalidToken)))
    return
  end
  local Mgr = self:GetNPCCrowManager()
  if nil == Mgr then
    return
  end
  local bUseDynamic = false
  if bVisible then
    bUseDynamic = self.bGMVisibleTrueUseDynamic == true
  else
    bUseDynamic = true == self.bGMVisibleFalseUseDynamic
  end
  local SuccessCount = 0
  for _, GroupDataTableID in ipairs(GroupDataTableIDs) do
    if Mgr:SetGroupVisibleByDataTableID(GroupDataTableID, bVisible, bUseDynamic) then
      SuccessCount = SuccessCount + 1
    else
      _SP.Logger.LogWarn(string.format("[NPCCrowd][GM] SetGroupVisible not found: GroupDataTableID=%d, bUseDynamic=%s", GroupDataTableID, tostring(bUseDynamic)))
    end
  end
  _SP.Logger.LogFormat("[NPCCrowd][GM] SetGroupVisible: Count=%d, Success=%d, bVisible=%s, bUseDynamic=%s", #GroupDataTableIDs, SuccessCount, tostring(bVisible), tostring(bUseDynamic))
end

function s_BW_NPCCrowd_Manager:GM_PrintDebugInfo()
  local Mgr = self:GetNPCCrowManager()
  if nil == Mgr then
    return
  end
  _SP.Logger.LogFormat("[NPCCrowd][GM] %s", Mgr:GetDebugInfo())
  local Count = 0
  for Key, RuntimeGroupID in pairs(self.GMCreatedGroups) do
    _SP.Logger.LogFormat("[NPCCrowd][GM]   GMCreated: Key=%s, RuntimeGroupID=%d", tostring(Key), RuntimeGroupID)
    Count = Count + 1
  end
  _SP.Logger.LogFormat("[NPCCrowd][GM] Total GM created groups: %d (S_=Static, D_=Dynamic)", Count)
end

function s_BW_NPCCrowd_Manager:GM_DestroyAllGMGroups()
  local Mgr = self:GetNPCCrowManager()
  if nil == Mgr then
    return
  end
  local Count = 0
  for _, RuntimeGroupID in pairs(self.GMCreatedGroups) do
    if RuntimeGroupID and RuntimeGroupID > 0 then
      Mgr:DestroyGroup(RuntimeGroupID)
      Count = Count + 1
    end
  end
  self.GMCreatedGroups = {}
  _SP.Logger.LogFormat("[NPCCrowd][GM] DestroyAllGMGroups: %d groups destroyed", Count)
end

function s_BW_NPCCrowd_Manager:GM_DrawMiniMap()
  local Mgr = self:GetNPCCrowManager()
  if nil == Mgr then
    return
  end
  Mgr:DrawMinimap()
  _SP.Logger.Log("[NPCCrowd][GM] DrawMinimap enabled")
end

function s_BW_NPCCrowd_Manager:GM_HideMiniMap()
  local Mgr = self:GetNPCCrowManager()
  if nil == Mgr then
    return
  end
  Mgr:HideMinimap()
  _SP.Logger.Log("[NPCCrowd][GM] DrawMinimap disabled")
end

function s_BW_NPCCrowd_Manager:GM_SetMinimapDrawScale(ScaleStr)
  local Scale = tonumber(ScaleStr)
  if nil == Scale or Scale <= 0 then
    _SP.Logger.LogWarn(string.format("[NPCCrowd][GM] SetMinimapDrawScale invalid: %s", tostring(ScaleStr)))
    return
  end
  local Mgr = self:GetNPCCrowManager()
  if nil == Mgr then
    return
  end
  Mgr:SetMinimapDrawScale(Scale)
  _SP.Logger.LogFormat("[NPCCrowd][GM] SetMinimapDrawScale: %f", Scale)
end

function s_BW_NPCCrowd_Manager:OnActive()
end

function s_BW_NPCCrowd_Manager:OnClear(WaitingList)
  self:ClearScenarioPlayingState()
  if self.OnScaleLevelChangedBindID ~= nil then
    _SP.DynamicScaleSystem:UnRegisterCurrentScaleLevelChangedDelegate(self.OnScaleLevelChangedBindID)
    self.OnScaleLevelChangedBindID = nil
  end
end

function s_BW_NPCCrowd_Manager:OnUnInitialize()
  self:ClearScenarioPlayingState()
  local Mgr = self:GetNPCCrowManager()
  if nil ~= Mgr then
    Mgr:DeactiveSystem()
  end
  if nil ~= self.OnScaleLevelChangedBindID then
    _SP.DynamicScaleSystem:UnRegisterCurrentScaleLevelChangedDelegate(self.OnScaleLevelChangedBindID)
    self.OnScaleLevelChangedBindID = nil
  end
  _SP.CppEventCenter:UnRegisterCppEvent(self.AssetsPreparedID)
  _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnEnterWorldStateHandle)
  _SP.WorldStateSystem:UnRegisterOnWorldStateLeave(self.OnLeaveWorldStateHandle)
  if nil ~= self.InstanceSystem then
    if nil ~= self.DynamicSystemNameIndex then
      self.InstanceSystem:UnregisterDynamicSystemNameIndex(self.DynamicSystemNameIndex)
    end
    if nil ~= self.DynamicInstanceStateChangeBindID then
      self.InstanceSystem:UnRegisterOnDynamicInstanceStateChangeEvent(self.DynamicInstanceStateChangeBindID)
      self.DynamicInstanceStateChangeBindID = nil
    end
    if nil ~= self.InstanceStateChangedEventID then
      self.InstanceSystem:UnRegisterOnInstanceStateChangeEvent(self.SystemNameIndex, self.InstanceStateChangedEventID)
      self.InstanceStateChangedEventID = nil
    end
  end
  local TaskModule = self.ParentSubModule.MainModule:GetSubModule("GameTaskSystem")
  if nil ~= TaskModule then
    local TaskInfoSystem = TaskModule:GetSubModuleSystem("TaskInfoSystem")
    if TaskInfoSystem then
      if nil ~= self.OnTaskPersistentCreateBindID then
        TaskInfoSystem.MultiCastDelegate_OnTaskPersistentCreate:UnRegister(self.OnTaskPersistentCreateBindID)
        self.OnTaskPersistentCreateBindID = nil
      end
      if nil ~= self.OnTaskPersistentDestroyBindID then
        TaskInfoSystem.MultiCastDelegate_OnTaskPersistentDestroy:UnRegister(self.OnTaskPersistentDestroyBindID)
        self.OnTaskPersistentDestroyBindID = nil
      end
    end
  end
  if self.NPCCrowdEnableHandle then
    self.SystemStateObserver:UnRegisterOnFunctionalStateChanged(self.NPCCrowdEnableHandle)
    self.NPCCrowdEnableHandle = nil
  end
  local Mgr = self:GetNPCCrowManager()
  if nil ~= Mgr then
    for _, RuntimeGroupID in pairs(self.GroupDataID2RuntimeGroupID) do
      if RuntimeGroupID and RuntimeGroupID > 0 then
        Mgr:DestroyGroup(RuntimeGroupID)
      end
    end
    if nil ~= self.DynamicGroups then
      for _, Entry in pairs(self.DynamicGroups) do
        if Entry and Entry.RuntimeGroupID and Entry.RuntimeGroupID > 0 then
          Mgr:DestroyGroup(Entry.RuntimeGroupID)
        end
      end
    end
    if nil ~= self.GMCreatedGroups then
      for _, RuntimeGroupID in pairs(self.GMCreatedGroups) do
        if RuntimeGroupID and RuntimeGroupID > 0 then
          Mgr:DestroyGroup(RuntimeGroupID)
        end
      end
    end
  end
  self.GroupDataID2RuntimeGroupID = {}
  self.CachedStaticStreamingList = {}
  self.DynamicInstances = {}
  self.DynamicGroups = {}
  self.GMCreatedGroups = {}
end

function s_BW_NPCCrowd_Manager:ClearScenarioPlayingState()
  if self.ScenarioSys ~= nil and nil ~= self.OnScenarioWorldStateChangedID then
    self.ScenarioSys.MultiCastDelegate_OnScenarioWorldStateChanged:UnRegister(self.OnScenarioWorldStateChangedID)
  end
  self.OnScenarioWorldStateChangedID = nil
  self.ScenarioSys = nil
  self.ScenarioPlayingState = {bScenario_B_Playing = false, bScenario_C_Playing = false}
  local Mgr = self:GetNPCCrowManager()
  if nil ~= Mgr then
    Mgr:SetScenarioPlaying(false)
  end
end

function s_BW_NPCCrowd_Manager:OnScenarioWorldStateChanged(bEnter, ScenarioType)
  local ScenarioTypeConfig = _SP.DataManager.DataEnumTypeConfig.ScenarioType
  if ScenarioType == ScenarioTypeConfig.B then
    self.ScenarioPlayingState.bScenario_B_Playing = bEnter
  elseif ScenarioType == ScenarioTypeConfig.C then
    self.ScenarioPlayingState.bScenario_C_Playing = bEnter
  else
    return
  end
  local Mgr = self:GetNPCCrowManager()
  if nil ~= Mgr then
    Mgr:SetScenarioPlaying(self.ScenarioPlayingState.bScenario_B_Playing or self.ScenarioPlayingState.bScenario_C_Playing)
  end
end

function s_BW_NPCCrowd_Manager:OnEnterWorldState(fromState, toState)
end

function s_BW_NPCCrowd_Manager:OnLeaveWorldState(fromState, toState)
end

function s_BW_NPCCrowd_Manager:CPPCallBack_OnAssetsPrepared()
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
end

function s_BW_NPCCrowd_Manager:OnInstanceStateChanged(InstanceState, SystemNameIndex, InstanceIDs)
  if SystemNameIndex ~= self.SystemNameIndex then
    return
  end
  _SP.Logger.Log(string.format("s_BW_NPCCrowd_Manager:OnInstanceStateChanged, State=%d, SystemNameIndex=%d, InstanceIDs=%s", InstanceState, SystemNameIndex, table.concat(InstanceIDs, ",")))
  if InstanceState == UE.ESPLEInstancesState.Active then
    for _, GroupDataID in pairs(InstanceIDs) do
      self.CachedStaticStreamingList[GroupDataID] = true
      self:CreateGroupIfNeeded(GroupDataID)
    end
  elseif InstanceState == UE.ESPLEInstancesState.Deactive then
    for _, GroupDataID in pairs(InstanceIDs) do
      self.CachedStaticStreamingList[GroupDataID] = nil
      self:DestroyGroupIfNeeded(GroupDataID)
    end
  end
end

function s_BW_NPCCrowd_Manager:OnDynamicInstanceStateChange(InstanceState, SystemNameIndex, InstanceIDs)
  if SystemNameIndex ~= self.DynamicSystemNameIndex then
    return
  end
  _SP.Logger.Log(string.format("s_BW_NPCCrowd_Manager:OnDynamicInstanceStateChange, State=%d, SystemNameIndex=%d, InstanceIDs=%s", InstanceState, SystemNameIndex, table.concat(InstanceIDs, ",")))
  local bActive = InstanceState == UE.ESPLEInstancesState.Active
  local bDeactive = InstanceState == UE.ESPLEInstancesState.Deactive
  if not bActive and not bDeactive then
    return
  end
  for _, InstanceID in pairs(InstanceIDs) do
    local Entry = self.DynamicInstances[InstanceID]
    if nil == Entry then
      Entry = {GroupDataTableID = nil, StreamingActive = false}
      self.DynamicInstances[InstanceID] = Entry
    end
    Entry.StreamingActive = bActive
    self:RefreshDynamicCrowdGroup(InstanceID)
  end
end

function s_BW_NPCCrowd_Manager:OnTaskPersistentCreate(Data)
  if nil == Data or nil == Data.SystemType then
    return
  end
  if Data.SystemType ~= _SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType.NPCCrowdTemplate then
    return
  end
  local InstanceID = self:ConvertTaskToInstanceID(Data)
  if nil == InstanceID then
    _SP.Logger.LogWarn(string.format("[NPCCrowd] OnTaskPersistentCreate: ConvertTaskToInstanceID returned nil, TaskID=%s", tostring(Data.TaskID)))
    return
  end
  local GroupDataTableID = Data.TemplateID
  if nil == GroupDataTableID then
    _SP.Logger.LogWarn(string.format("[NPCCrowd] OnTaskPersistentCreate: TemplateID is nil, TaskID=%s", tostring(Data.TaskID)))
    return
  end
  _SP.Logger.Log(string.format("[NPCCrowd] OnTaskPersistentCreate: TaskID=%s InstanceID=%s GroupDataTableID=%s", tostring(Data.TaskID), tostring(InstanceID), tostring(GroupDataTableID)))
  local Entry1 = self.DynamicInstances[InstanceID]
  if nil == Entry1 then
    Entry1 = {GroupDataTableID = GroupDataTableID, StreamingActive = false}
    self.DynamicInstances[InstanceID] = Entry1
  else
    Entry1.GroupDataTableID = GroupDataTableID
  end
  local Entry2 = self.DynamicGroups[GroupDataTableID]
  if nil == Entry2 then
    Entry2 = {TaskActive = true, RuntimeGroupID = nil}
    self.DynamicGroups[GroupDataTableID] = Entry2
  else
    Entry2.TaskActive = true
  end
  self:RefreshDynamicCrowdGroup(InstanceID)
end

function s_BW_NPCCrowd_Manager:OnTaskPersistentDestroy(Data)
  if nil == Data or nil == Data.SystemType then
    return
  end
  if Data.SystemType ~= _SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType.NPCCrowdTemplate then
    return
  end
  local InstanceID = self:ConvertTaskToInstanceID(Data)
  if nil == InstanceID then
    return
  end
  local GroupDataTableID = Data.TemplateID
  if nil == GroupDataTableID then
    return
  end
  _SP.Logger.Log(string.format("[NPCCrowd] OnTaskPersistentDestroy: TaskID=%s InstanceID=%s GroupDataTableID=%s", tostring(Data.TaskID), tostring(InstanceID), tostring(GroupDataTableID)))
  local Entry2 = self.DynamicGroups[GroupDataTableID]
  if nil ~= Entry2 then
    Entry2.TaskActive = false
  end
  self:RefreshDynamicCrowdGroup(InstanceID)
end

function s_BW_NPCCrowd_Manager:RefreshDynamicCrowdGroup(InstanceID)
  local Entry1 = self.DynamicInstances[InstanceID]
  if nil == Entry1 or nil == Entry1.GroupDataTableID then
    return
  end
  local GroupDataTableID = Entry1.GroupDataTableID
  local Entry2 = self.DynamicGroups[GroupDataTableID]
  if nil == Entry2 then
    return
  end
  local bShouldExist = Entry2.TaskActive == true and true == Entry1.StreamingActive
  local Mgr = self:GetNPCCrowManager()
  if nil == Mgr then
    return
  end
  if nil ~= Entry2.RuntimeGroupID then
    if not bShouldExist then
      _SP.Logger.LogFormat("[NPCCrowd] RefreshDynamic Remove: InstanceID=%s GroupDataTableID=%d RuntimeGroupID=%d", tostring(InstanceID), GroupDataTableID, Entry2.RuntimeGroupID)
      Mgr:DestroyGroup(Entry2.RuntimeGroupID)
      Entry2.RuntimeGroupID = nil
    end
  elseif bShouldExist then
    local RuntimeGroupID = Mgr:CreateGroupByDataTable(GroupDataTableID, true, false)
    if nil ~= RuntimeGroupID and RuntimeGroupID > 0 then
      Entry2.RuntimeGroupID = RuntimeGroupID
      _SP.Logger.LogFormat("[NPCCrowd] RefreshDynamic Add: InstanceID=%s GroupDataTableID=%d RuntimeGroupID=%d", tostring(InstanceID), GroupDataTableID, RuntimeGroupID)
    else
      _SP.Logger.LogWarn(string.format("[NPCCrowd] RefreshDynamic Add failed: GroupDataTableID=%s", tostring(GroupDataTableID)))
    end
  end
end

function s_BW_NPCCrowd_Manager:CreateGroupIfNeeded(GroupDataID)
  if self.GroupDataID2RuntimeGroupID[GroupDataID] ~= nil then
    return
  end
  local Mgr = self:GetNPCCrowManager()
  if nil == Mgr then
    return
  end
  local RuntimeGroupID = Mgr:CreateGroupByDataTable(GroupDataID, false, false)
  if nil ~= RuntimeGroupID and RuntimeGroupID > 0 then
    self.GroupDataID2RuntimeGroupID[GroupDataID] = RuntimeGroupID
  else
    _SP.Logger.LogWarn(string.format("s_BW_NPCCrowd_Manager:CreateGroupIfNeeded CreateGroupByDataTable failed, GroupDataID=%s", tostring(GroupDataID)))
  end
end

function s_BW_NPCCrowd_Manager:DestroyGroupIfNeeded(GroupDataID)
  if self.CachedStaticStreamingList[GroupDataID] then
    return
  end
  local RuntimeGroupID = self.GroupDataID2RuntimeGroupID[GroupDataID]
  if nil == RuntimeGroupID then
    return
  end
  local Mgr = self:GetNPCCrowManager()
  if nil == Mgr then
    return
  end
  Mgr:DestroyGroup(RuntimeGroupID)
  self.GroupDataID2RuntimeGroupID[GroupDataID] = nil
end

function s_BW_NPCCrowd_Manager:GetNPCCrowManager()
  local NPCCrowdManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UNPCCrowdManager.StaticClass())
  if nil == NPCCrowdManager then
    _SP.Logger.LogWarn(string.format("NPCCrowdManager is nil"))
    return nil
  end
  return NPCCrowdManager
end

function s_BW_NPCCrowd_Manager:OnScaleLevelChanged()
  local ScalePlatform = _SP.DynamicScaleSystem:GetScalePlatform()
  local ScaleLevel = _SP.DynamicScaleSystem:GetCurrentScaleLevel()
  local Config = self.ParentSubModule.SubModuleConfig.DynamicScaleConfig
  local PlatformConfig = Config and Config[ScalePlatform]
  local LevelConfig = PlatformConfig and PlatformConfig[ScaleLevel]
  if nil == LevelConfig then
    _SP.Logger.LogWarn(string.format("[NPCCrowd] Missing scale config, Platform=%s, Level=%s", tostring(ScalePlatform), tostring(ScaleLevel)))
    return
  end
  local Mgr = self:GetNPCCrowManager()
  if nil ~= Mgr then
    Mgr:SetPerformanceConfig(LevelConfig.VisibleRangeRadius, LevelConfig.CameraFOV, LevelConfig.MaxPoolSize, LevelConfig.MaxShowCount, LevelConfig.ScenarioMaxShowCount, LevelConfig.MaxAcquirePerFrame)
  end
end

function s_BW_NPCCrowd_Manager:OnNPCCrowdStateChanged(bDisable)
  self:SetGlobalVisible(not bDisable)
end

function s_BW_NPCCrowd_Manager:SetGlobalVisible(bVisible)
  local Mgr = self:GetNPCCrowManager()
  if nil == Mgr then
    return
  end
  Mgr:SetGlobalVisible(bVisible)
  _SP.Logger.LogFormat("[NPCCrowd] SetGlobalVisible = %s", tostring(bVisible))
end

return s_BW_NPCCrowd_Manager
