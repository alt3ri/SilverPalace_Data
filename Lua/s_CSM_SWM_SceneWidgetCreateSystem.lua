local s_CSM_SWM_SceneWidgetCreateSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local WidgetOutAnimTimeMax = 0.5

function s_CSM_SWM_SceneWidgetCreateSystem:OnConstruct(waitingList)
  self.Controllers = {}
end

function s_CSM_SWM_SceneWidgetCreateSystem:OnInitialize(waitingList)
  self.Handle_RequestUIBlueprint = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.SceneWidgetRequestUIBlueprint, self, self.OnSceneWidgetRequestUIBlueprint)
  self.Handle_DestroyUIBlueprint = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.SceneWidgetDestroyUIBlueprint, self, self.OnSceneWidgetDestroyUIBlueprint)
  self.DestoryBeforeCreateSceneWidgetComponentList = {}
  self.DestoryUITimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.DestoryUITimer:Bind(self, self.OnDestoryTimerEnd)
  self.DestoryUITimer:Start(true, WidgetOutAnimTimeMax)
  self.WaitingDestorySceneWidgetComponentList = {}
  self.MarkedDestoryList = {}
  self.WidgetTypeTbl = {}
  self.UserWidgetClassHandleTbl = {}
  self.CachedSceneComponentVisibleState = {}
  self.UIPoolHandleMap = {}
  self.WidgetPoolSceneWidgetIdMap = {}
  self.WaitUIPoolExpansionSceneWidgetComponentIDMap = {}
  self.UIPoolWidgetCount = {
    ["/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_SceneWidgetManager/UMG_HealthWidget_Monster_New.UMG_HealthWidget_Monster_New_C"] = 10,
    ["/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_SceneWidgetManager/UMG_HealthWidget_Monster_Elite_New.UMG_HealthWidget_Monster_Elite_New_C"] = 10,
    ["/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Navigation/UMG_Navigation_NPC_Title.UMG_Navigation_NPC_Title_C"] = 10,
    ["/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_SceneWidgetManager/UMG_NPCDialogue.UMG_NPCDialogue_C"] = 10
  }
  self.UIPoolWidgetExpansionCount = 5
  self.DynamicScaleChangeEventID = _SP.DynamicScaleSystem:RegisterCurrentScaleLevelChangedDelegate(self, self.OnDynamicScaleChange)
  self:OnDynamicScaleChange()
  for WidgetBluePrintPath, WidgetCount in pairs(self.UIPoolWidgetCount) do
    local PoolHandle = _SP.UIManager:CreateUIPool(WidgetBluePrintPath, WidgetCount, self.ParentSubModule, nil, self, self.OnUIPoolHandleCreated, WidgetBluePrintPath)
    if PoolHandle then
      self.UIPoolHandleMap[WidgetBluePrintPath] = PoolHandle
    else
      _SP.Logger.LogWarn("s_CSM_SWM_SceneWidgetCreateSystem:CreateUIPool failed path=%s", tostring(WidgetBluePrintPath))
    end
  end
end

function s_CSM_SWM_SceneWidgetCreateSystem:OnClear(waitingList)
  _SP.CppEventCenter:UnRegisterCppEvent(self.Handle_RequestUIBlueprint)
  _SP.CppEventCenter:UnRegisterCppEvent(self.Handle_DestroyUIBlueprint)
end

function s_CSM_SWM_SceneWidgetCreateSystem:OnUnInitialize()
  for _, v in pairs(self.WaitingDestorySceneWidgetComponentList) do
    self:OnSceneWidgetDestroyUIBlueprint(v)
    _SP.UIManager:DestroySceneWidget(v)
  end
  for _, v in pairs(self.MarkedDestoryList) do
    self:OnSceneWidgetDestroyUIBlueprint(v)
    _SP.UIManager:DestroySceneWidget(v)
  end
  for SceneWidgetComponentID, v in pairs(self.Controllers) do
    self:OnSceneWidgetDestroyUIBlueprint(SceneWidgetComponentID)
  end
  self.Controllers = nil
  for _, HandleIDList in pairs(self.UserWidgetClassHandleTbl or {}) do
    for _, HandleID in pairs(HandleIDList) do
      _SP.UIManager.UILoader:ReleaseLoadedAsset(HandleID)
    end
  end
  self:ReleaseUIPoolHandle()
  if self.DynamicScaleChangeEventID then
    _SP.DynamicScaleSystem:UnRegisterCurrentScaleLevelChangedDelegate(self.DynamicScaleChangeEventID)
  end
  self.UserWidgetClassHandleTbl = nil
  self.WidgetTypeTbl = nil
  self.WaitingDestorySceneWidgetComponentList = nil
  self.MarkedDestoryList = nil
  self.DestoryUITimer = nil
  self.DestoryBeforeCreateSceneWidgetComponentList = nil
end

function s_CSM_SWM_SceneWidgetCreateSystem:OnCoreTick(deltaTime)
  if self.ParentSubModule:IsGlobalSystemPauseActive(UE.ESPGameSystemPauseType.UIOpen) then
    if self.DestoryUITimer and not self.DestoryUITimer.bPause then
      self.DestoryUITimer:Pause()
      self:OnDestoryTimerEnd()
    end
    return
  end
  if self.DestoryUITimer then
    self.DestoryUITimer:TickEvent(deltaTime)
  end
end

function s_CSM_SWM_SceneWidgetCreateSystem:FindSceneWidgetSystem(WidgetType)
  local Config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SceneWidgetStyleTable, WidgetType)
  if nil == Config then
    return nil
  end
  local SystemName = Config.SystemName
  return self.ParentSubModule:GetSubModuleSystem(SystemName)
end

function s_CSM_SWM_SceneWidgetCreateSystem:GetSceneWidgetBlueprintPath(WidgetType)
  local Config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SceneWidgetStyleTable, WidgetType)
  if nil == Config then
    return nil
  end
  local Path = Config.WidgetPath
  return Path
end

function s_CSM_SWM_SceneWidgetCreateSystem:GetSceneWidgetControllerPath(WidgetType)
  local Config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SceneWidgetStyleTable, WidgetType)
  if nil == Config then
    return nil
  end
  local Path = Config.ControllerPath
  return Path
end

function s_CSM_SWM_SceneWidgetCreateSystem:RequestDestroySceneWidget(SceneWidgetComponentID)
  _SP.UIManager:UILog("s_CSM_SWM_SceneWidgetCreateSystem:RequestDestroySceneWidget SceneWidgetComponentID:%q", SceneWidgetComponentID)
  if self.Controllers[SceneWidgetComponentID] ~= nil then
    if nil ~= self.Controllers[SceneWidgetComponentID].TryPlayCommonOutAnim and self.Controllers[SceneWidgetComponentID]:TryPlayCommonOutAnim() then
      table.insert(self.WaitingDestorySceneWidgetComponentList, SceneWidgetComponentID)
      self.DestoryUITimer:Continue()
    else
      self:OnSceneWidgetDestroyUIBlueprint(SceneWidgetComponentID)
      _SP.UIManager:DestroySceneWidget(SceneWidgetComponentID)
    end
  else
    self.DestoryBeforeCreateSceneWidgetComponentList[SceneWidgetComponentID] = true
    self.WaitUIPoolExpansionSceneWidgetComponentIDMap[SceneWidgetComponentID] = nil
    _SP.Logger.LogFormat("s_CSM_SWM_SceneWidgetCreateSystem:OnSceneWidgetDestroyUIBlueprint Controller is nil SceneWidgetComponentID : %s", tostring(SceneWidgetComponentID))
  end
end

function s_CSM_SWM_SceneWidgetCreateSystem:OnDestoryTimerEnd()
  if #self.MarkedDestoryList > 0 then
    for _, v in ipairs(self.MarkedDestoryList) do
      self:OnSceneWidgetDestroyUIBlueprint(v)
      _SP.UIManager:DestroySceneWidget(v)
    end
    self.MarkedDestoryList = {}
  end
  if #self.WaitingDestorySceneWidgetComponentList > 0 then
    _SP.CopyTable(self.WaitingDestorySceneWidgetComponentList, self.MarkedDestoryList)
    self.WaitingDestorySceneWidgetComponentList = {}
  end
  if 0 == #self.WaitingDestorySceneWidgetComponentList and 0 == #self.MarkedDestoryList then
    self.DestoryUITimer:Pause()
  end
end

function s_CSM_SWM_SceneWidgetCreateSystem:OnSceneWidgetDestroyUIBlueprint(SceneWidgetComponentID, bForce)
  _SP.UIManager:UILog("s_CSM_SWM_SceneWidgetCreateSystem:OnSceneWidgetDestroyUIBlueprint SceneWidgetComponentID:%q", SceneWidgetComponentID)
  if self.Controllers == nil then
    return
  end
  if self.Controllers[SceneWidgetComponentID] ~= nil then
    local ControllerId = self.Controllers[SceneWidgetComponentID].ControllerID
    if type(self.Controllers[SceneWidgetComponentID].OnUnInitialize_SceneWidgetControllerBase) == "function" then
      self.Controllers[SceneWidgetComponentID]:OnUnInitialize_SceneWidgetControllerBase()
    end
    if self.WidgetPoolSceneWidgetIdMap[SceneWidgetComponentID] then
      self:ReturnWidgetToPool(SceneWidgetComponentID)
    else
      _SP.UIManager.UILoader:DestroyCreatedUserWidget(ControllerId)
    end
    self.Controllers[SceneWidgetComponentID] = nil
  elseif nil ~= self.DestoryBeforeCreateSceneWidgetComponentList[SceneWidgetComponentID] then
    _SP.UIManager:UILog("s_CSM_SWM_SceneWidgetCreateSystem:DestorySceneWidget SceneWidgetComponentID : %q is marked destoryed", SceneWidgetComponentID)
    self.DestoryBeforeCreateSceneWidgetComponentList[SceneWidgetComponentID] = nil
  end
  self.WaitUIPoolExpansionSceneWidgetComponentIDMap[SceneWidgetComponentID] = nil
end

function s_CSM_SWM_SceneWidgetCreateSystem:OnSceneWidgetRequestUIBlueprint(SceneWidgetComponentID)
  _SP.UIManager:UILog("s_CSM_SWM_SceneWidgetCreateSystem:OnSceneWidgetRequestUIBlueprint SceneWidgetComponentID : %q", SceneWidgetComponentID)
  local WidgetType = self:GetWidgetType(SceneWidgetComponentID)
  local WidgetBluePrintPath = self:GetSceneWidgetBlueprintPath(WidgetType)
  _SP.UIManager:UILog("s_CSM_SWM_SceneWidgetCreateSystem:OnSceneWidgetRequestUIBlueprint WidgetType : %q, WidgetPath:%q", WidgetType, WidgetBluePrintPath)
  if nil == WidgetBluePrintPath then
    return
  end
  local WidgetControllerPath = self:GetSceneWidgetControllerPath(WidgetType)
  _SP.UIManager:UILog("s_CSM_SWM_SceneWidgetCreateSystem:OnSceneWidgetRequestUIBlueprint WidgetType : %q, WidgetControllerPath:%q", WidgetType, WidgetControllerPath)
  if nil == WidgetControllerPath then
    return
  end
  local bUIPoolRequestSuccess = self:RequestWidgetFromPool(SceneWidgetComponentID, WidgetType, WidgetBluePrintPath, WidgetControllerPath)
  if bUIPoolRequestSuccess then
    _SP.UIManager:UILog("s_CSM_SWM_SceneWidgetCreateSystem:OnSceneWidgetRequestUIBlueprint RequestWidgetFromPool WidgetType : %q, WidgetControllerPath:%q", WidgetType, WidgetControllerPath)
    return
  elseif nil ~= self.WaitUIPoolExpansionSceneWidgetComponentIDMap[SceneWidgetComponentID] then
    return
  end
  if nil == self.UserWidgetClassHandleTbl[WidgetType] then
    self.WidgetTypeTbl[WidgetType] = {
      WidgetName = "SceneWidgetCreated",
      WindowLayer = _SP.CommonDefine.UIWindowLayer.Min,
      WidgetPath = WidgetBluePrintPath,
      ZOrder = -1,
      LuaFile = WidgetControllerPath,
      SystemName = "SceneWidgetCreateSystem",
      bLoadFinish = false,
      NeedCreateIDTbl = {SceneWidgetComponentID},
      ClassHandleID = -1
    }
    self.UserWidgetClassHandleTbl[WidgetType] = _SP.UIManager.UILoader:LoadUserWidget_Dynamic(self.ParentSubModule, {
      self.WidgetTypeTbl[WidgetType]
    }, "SceneWidgetCreateSystem", self, self.OnWidgetBlueprintLoadFinish, WidgetType, WidgetBluePrintPath)
  elseif self.WidgetTypeTbl[WidgetType].bLoadFinish == false then
    table.insert(self.WidgetTypeTbl[WidgetType].NeedCreateIDTbl, SceneWidgetComponentID)
  else
    _SP.UIManager.UILoader:CreateUserWidget_Dynamic(self.UserWidgetClassHandleTbl[WidgetType], false, self.ParentSubModule, self.ParentSubModule:GetViewModel().ViewModelID, self, self.OnUIBlueprintCreated, SceneWidgetComponentID, WidgetBluePrintPath)
  end
end

function s_CSM_SWM_SceneWidgetCreateSystem:OnWidgetBlueprintLoadFinish(HandleID, LoadedAssetList, WidgetType, WidgetPath)
  if self.UserWidgetClassHandleTbl[WidgetType] ~= nil and nil ~= self.ParentSubModule and nil ~= self.ParentSubModule:GetViewModel() then
    self.WidgetTypeTbl[WidgetType].bLoadFinish = true
    for i = 1, #self.WidgetTypeTbl[WidgetType].NeedCreateIDTbl do
      _SP.UIManager.UILoader:CreateUserWidget_Dynamic(self.UserWidgetClassHandleTbl[WidgetType], false, self.ParentSubModule, self.ParentSubModule:GetViewModel().ViewModelID, self, self.OnUIBlueprintCreated, self.WidgetTypeTbl[WidgetType].NeedCreateIDTbl[i], WidgetPath)
    end
    self.WidgetTypeTbl[WidgetType].NeedCreateIDTbl = {}
  end
end

function s_CSM_SWM_SceneWidgetCreateSystem:GetWidgetType(SceneWidgetComponentID)
  local WidgetType = _SP.UIManager:GetSceneWidgetComponentWidgetType(SceneWidgetComponentID)
  if self:FindSceneWidgetSystem(WidgetType) == "MonsterHealthWidgetSystem" then
    local ActorID = _SP.UIManager:GetSceneWidgetComponentActorID(SceneWidgetComponentID)
    local BattleMonsterModule = self:GetOtherSubModule("BattleMonsterSubModule")
    if nil ~= BattleMonsterModule then
      local TempType = BattleMonsterModule:GetSubModuleSystem("BattleMonster"):GetMonsterHealthWidgetType(ActorID)
      if 4 == TempType then
        WidgetType = -1
      elseif TempType >= 0 then
        WidgetType = TempType
      else
        WidgetType = -1
      end
    end
  end
  return WidgetType
end

local function DestroyUnclaimedUserWidgets(ControllerIDList)
  for _, ControllerID in ipairs(ControllerIDList or {}) do
    _SP.UIManager.UILoader:DestroyCreatedUserWidget(ControllerID)
  end
end

function s_CSM_SWM_SceneWidgetCreateSystem:OnUIBlueprintCreated(ControllerIDList, SceneWidgetComponentID, WidgetPath)
  _SP.UIManager:UILog("s_CSM_SWM_SceneWidgetCreateSystem:OnUIBlueprintCreated, SceneWidgetComponentID:%q, WidgetPath:%q", SceneWidgetComponentID, WidgetPath)
  local DestroyBeforeCreateList = self.DestoryBeforeCreateSceneWidgetComponentList
  if self.Controllers == nil or nil == DestroyBeforeCreateList or DestroyBeforeCreateList[SceneWidgetComponentID] then
    if self.Controllers and DestroyBeforeCreateList then
      self:OnSceneWidgetDestroyUIBlueprint(SceneWidgetComponentID)
    end
    DestroyUnclaimedUserWidgets(ControllerIDList)
    _SP.UIManager:DestroySceneWidget(SceneWidgetComponentID)
    _SP.UIManager:UILog("s_CSM_SWM_SceneWidgetCreateSystem:OnUIBlueprintCreated: SceneWidgetComponentID:%q was cancelled", SceneWidgetComponentID)
    return
  end
  local WidgetType = self:GetWidgetType(SceneWidgetComponentID)
  local WidgetControllerPath = self:GetSceneWidgetControllerPath(WidgetType)
  if nil == WidgetControllerPath then
    DestroyUnclaimedUserWidgets(ControllerIDList)
    return
  end
  local ControllerID = ControllerIDList[1]
  local ViewModel = self.ParentSubModule:GetViewModel()
  _SP.UIManager:SceneWidgetCreateOver(SceneWidgetComponentID, ViewModel:GetWidgetBlueprintObjectByID(ControllerID))
  self:InitNewController(ControllerID, SceneWidgetComponentID, WidgetType)
  if DestroyBeforeCreateList[SceneWidgetComponentID] then
    DestroyBeforeCreateList[SceneWidgetComponentID] = nil
    self:OnSceneWidgetDestroyUIBlueprint(SceneWidgetComponentID)
    _SP.UIManager:DestroySceneWidget(SceneWidgetComponentID)
  end
end

function s_CSM_SWM_SceneWidgetCreateSystem:InitNewController(ControllerID, SceneWidgetComponentID, WidgetType)
  local ActorID = _SP.UIManager:GetSceneWidgetComponentActorID(SceneWidgetComponentID)
  local ViewModel = self.ParentSubModule:GetViewModel()
  local Controller = ViewModel:GetWidgetLuaObjectByID(ControllerID)
  Controller.SceneWidgetComponentID = SceneWidgetComponentID
  Controller.WidgetType = WidgetType
  Controller.ActorID = ActorID
  Controller:OnInitialize_ControllerBase()
  if not Controller.bHideAfterCreate then
    Controller:OnShow_ControllerBase()
  else
    Controller:OnHide_ControllerBase()
  end
  self.Controllers[SceneWidgetComponentID] = Controller
end

function s_CSM_SWM_SceneWidgetCreateSystem:DebugHideSceneWidgetByType(WidgetType)
  for SceneWidgetComponentID, Controller in pairs(self.Controllers) do
    if nil == WidgetType or Controller.WidgetType == WidgetType then
      Controller:OnHide_ControllerBase()
    end
  end
end

function s_CSM_SWM_SceneWidgetCreateSystem:GetControllerBySceneWidgetComponentID(SceneWidgetComponentID)
  return self.Controllers[SceneWidgetComponentID]
end

function s_CSM_SWM_SceneWidgetCreateSystem:OnUIPoolHandleCreated(UIPoolHandle, WidgetBluePrintPath)
  if not UIPoolHandle then
    return
  end
  if self.UIPoolHandleMap[WidgetBluePrintPath] == nil then
    _SP.UIManager:DestroyUIPool(UIPoolHandle)
    return
  end
  self.UIPoolHandleMap[WidgetBluePrintPath] = UIPoolHandle
  self:RetryWaitUIPoolRequests(WidgetBluePrintPath)
end

function s_CSM_SWM_SceneWidgetCreateSystem:ReleaseUIPoolHandle()
  for _, UIPoolHandle in pairs(self.UIPoolHandleMap) do
    _SP.UIManager:DestroyUIPool(UIPoolHandle)
  end
  self.UIPoolHandleMap = {}
  self.WaitUIPoolExpansionSceneWidgetComponentIDMap = {}
  self.WidgetPoolSceneWidgetIdMap = {}
end

function s_CSM_SWM_SceneWidgetCreateSystem:OnUIPoolHandleExpansion(handleID)
  for BlueprintPath, UIPoolHandle in pairs(self.UIPoolHandleMap) do
    if UIPoolHandle and UIPoolHandle.HandleID == handleID then
      self:RetryWaitUIPoolRequests(BlueprintPath)
      return
    end
  end
end

function s_CSM_SWM_SceneWidgetCreateSystem:RetryWaitUIPoolRequests(BlueprintPath)
  local NeedRetrySceneWidgetComponentIDList = {}
  for SceneWidgetComponentID, WaitingBlueprintPath in pairs(self.WaitUIPoolExpansionSceneWidgetComponentIDMap) do
    if WaitingBlueprintPath == BlueprintPath then
      NeedRetrySceneWidgetComponentIDList[#NeedRetrySceneWidgetComponentIDList + 1] = SceneWidgetComponentID
    end
  end
  for _, SceneWidgetComponentID in pairs(NeedRetrySceneWidgetComponentIDList) do
    self.WaitUIPoolExpansionSceneWidgetComponentIDMap[SceneWidgetComponentID] = nil
    self:OnSceneWidgetRequestUIBlueprint(SceneWidgetComponentID)
  end
end

function s_CSM_SWM_SceneWidgetCreateSystem:RequestWidgetFromPool(SceneWidgetComponentID, WidgetType, BlueprintPath, ControllerPath)
  local UIPoolHandle = self.UIPoolHandleMap[BlueprintPath]
  if nil == UIPoolHandle then
    return false
  end
  if not UIPoolHandle:IsCreateFinishedAndIdle() then
    self.WaitUIPoolExpansionSceneWidgetComponentIDMap[SceneWidgetComponentID] = BlueprintPath
    return false
  end
  if nil == self.DestoryBeforeCreateSceneWidgetComponentList or self.DestoryBeforeCreateSceneWidgetComponentList[SceneWidgetComponentID] then
    self.WidgetPoolSceneWidgetIdMap[SceneWidgetComponentID] = nil
    self.WaitUIPoolExpansionSceneWidgetComponentIDMap[SceneWidgetComponentID] = nil
    _SP.UIManager:UILog("s_CSM_SWM_SceneWidgetCreateSystem:RequestWidgetFromPool: SceneWidgetComponentID:%d is marked destoryed", SceneWidgetComponentID)
    return true
  end
  local Widget = UIPoolHandle:Pick(self.ParentSubModule, nil)
  if not Widget then
    _SP.UIManager:ExpandUIPoolAsync(UIPoolHandle, self.UIPoolWidgetExpansionCount, self, self.OnUIPoolHandleExpansion)
    self.WaitUIPoolExpansionSceneWidgetComponentIDMap[SceneWidgetComponentID] = BlueprintPath
    return false
  end
  local DynamicWidgetInfo = {
    LuaFile = ControllerPath,
    ControllerName = "SceneWidgetCreatedFromPool",
    WidgetPath = BlueprintPath
  }
  local ControllerID = _SP.UIManager.UILoader:CreateDynamicControllerFromExistingUserWidget(Widget, self.ParentSubModule, nil, DynamicWidgetInfo)
  if nil == ControllerID or ControllerID <= 0 then
    UIPoolHandle:Push(Widget)
    return false
  end
  _SP.UIManager:SceneWidgetCreateOver(SceneWidgetComponentID, Widget)
  self:InitNewController(ControllerID, SceneWidgetComponentID, WidgetType)
  self.WidgetPoolSceneWidgetIdMap[SceneWidgetComponentID] = BlueprintPath
  self.WaitUIPoolExpansionSceneWidgetComponentIDMap[SceneWidgetComponentID] = nil
  return true
end

function s_CSM_SWM_SceneWidgetCreateSystem:ReturnWidgetToPool(SceneWidgetComponentID)
  local BlueprintPath = self.WidgetPoolSceneWidgetIdMap[SceneWidgetComponentID]
  if nil == BlueprintPath then
    return
  end
  self.WidgetPoolSceneWidgetIdMap[SceneWidgetComponentID] = nil
  local UIPoolHandle = self.UIPoolHandleMap[BlueprintPath]
  if nil == UIPoolHandle then
    return
  end
  local Controller = self:GetControllerBySceneWidgetComponentID(SceneWidgetComponentID)
  if nil == Controller or nil == Controller.WidgetBP then
    return
  end
  local ControllerID = Controller.ControllerID
  _SP.UIManager.UILoader:DestroyCreatedDynamicController(ControllerID)
  UIPoolHandle:Push(Controller.WidgetBP)
end

function s_CSM_SWM_SceneWidgetCreateSystem:OnDynamicScaleChange()
  local ScalePlatform = _SP.DynamicScaleSystem:GetScalePlatform()
  local ScaleLevel = _SP.DynamicScaleSystem:GetCurrentScaleLevel()
  if ScalePlatform == _SP.CommonEnumType.EDynamicScalePlatform.Mobile then
    self.bDisableAllAnimation = false
    if ScaleLevel <= _SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low then
      self.bDisableAllAnimation = true
    end
  end
end

function s_CSM_SWM_SceneWidgetCreateSystem:ToggleAllVisibleSceneWidgetVisibility()
  for SceneComponentID, _ in pairs(self.Controllers) do
    local bToggleResult = self.ParentSubModule:TryToggleSceneWidgetVisibilityBySceneWidgetID(SceneComponentID, false, false)
    if bToggleResult then
      self.CachedSceneComponentVisibleState[SceneComponentID] = false
    end
  end
end

function s_CSM_SWM_SceneWidgetCreateSystem:RestoreCachedSceneComponentVisibleState()
  for SceneComponentID, bCachedVisibleState in pairs(self.CachedSceneComponentVisibleState) do
    self.ParentSubModule:UpdateSceneWidgetVisibility(SceneComponentID, not bCachedVisibleState)
  end
  self.CachedSceneComponentVisibleState = {}
end

return s_CSM_SWM_SceneWidgetCreateSystem
