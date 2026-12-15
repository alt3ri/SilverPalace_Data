local s_CSM_SWM_HeadIconWidgetSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_SWM_HeadIconWidgetSystem:OnConstruct(WaitingList)
  self.WidgetControllers = {}
  self.PendingUpdateVisibleWidgetCompIDMap = {}
  self.HeadIconInfoLUT = {}
  self.OnHeadIconShowTypeChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.HeadIconInteractingObjectHandles = {}
  setmetatable(self.HeadIconInteractingObjectHandles, {__mode = "v"})
  self.TimerEvent_IconShowTypeCheck = _SP.DeclarationUtil:LuaTimerEvent()
  self.IconShowTypeCheckInterval = 0.5
  self.WidgetSystemContextMapping = {}
end

function s_CSM_SWM_HeadIconWidgetSystem:OnInitialize(WaitingList)
  self.TimerEvent_IconShowTypeCheck:Bind(self, self.OnRefreshIconShowType)
  self.TimerEvent_IconShowTypeCheck:Start(true, self.IconShowTypeCheckInterval)
  self.TimerEvent_IconShowTypeCheck:Pause()
  if _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.WantedPoster then
    _SP.Logger.Log("s_CSM_SWM_HeadIconWidgetSystem:OnInitialize CurrentModuleType == WantedPoster, use other setting")
    self.HeadIconConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_FunctionalNPCConfig)[2]
  else
    self.HeadIconConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_FunctionalNPCConfig)[1]
  end
end

function s_CSM_SWM_HeadIconWidgetSystem:OnUnInitialize()
end

function s_CSM_SWM_HeadIconWidgetSystem:OnClear(WaitingList)
  for _, Controller in pairs(self.WidgetControllers) do
    self:UnregisterController(Controller.SceneWidgetComponentID)
  end
  self.PendingUpdateVisibleWidgetCompIDMap = {}
  self.TimerEvent_IconShowTypeCheck:Reset()
  self.TimerEvent_IconShowTypeCheck = nil
end

function s_CSM_SWM_HeadIconWidgetSystem:OnCoreTick(DeltaTime)
  if self.TimerEvent_IconShowTypeCheck then
    self.TimerEvent_IconShowTypeCheck:TickEvent(DeltaTime)
  end
end

function s_CSM_SWM_HeadIconWidgetSystem:RegisterController(SceneWidgetComponentID, Controller)
  assert(Controller)
  if self.WidgetControllers[SceneWidgetComponentID] ~= nil then
    _SP.Logger.LogWarn("Controller already exist, actor id: %d, widget path: %d", SceneWidgetComponentID, Controller.WidgetPath)
  end
  self.WidgetControllers[SceneWidgetComponentID] = Controller
  local HeadIconInfo = self:GetHeadIconInfo(SceneWidgetComponentID)
  if HeadIconInfo and nil ~= HeadIconInfo.IconOffset then
    local SceneWidgetManager = self.ParentSubModule
    SceneWidgetManager:SetSceneWidgetLocation(SceneWidgetComponentID, HeadIconInfo.IconOffset.x, HeadIconInfo.IconOffset.y, HeadIconInfo.IconOffset.z)
  end
  if Controller and nil ~= self.PendingUpdateVisibleWidgetCompIDMap[SceneWidgetComponentID] then
    local bVisible = self.PendingUpdateVisibleWidgetCompIDMap[SceneWidgetComponentID]
    if Controller.SetRootWidgetVisible then
      _SP.UIManager:UILog("s_CSM_SWM_HeadIconWidgetSystem:RegisterController Check PendingUpdateVisibleWidgetCompIDMap SceneWidgetComponentID : %s , bVisible : %s", tostring(SceneWidgetComponentID), tostring(bVisible))
      Controller:SetRootWidgetVisible(bVisible)
    end
    self.PendingUpdateVisibleWidgetCompIDMap[SceneWidgetComponentID] = nil
  end
end

function s_CSM_SWM_HeadIconWidgetSystem:UnregisterController(SceneWidgetComponentID)
  local WidgetControl = self.WidgetControllers[SceneWidgetComponentID]
  if WidgetControl then
    self.WidgetControllers[SceneWidgetComponentID] = nil
  end
  self:UnregisterInteractingObject(SceneWidgetComponentID)
  self.PendingUpdateVisibleWidgetCompIDMap[SceneWidgetComponentID] = nil
end

function s_CSM_SWM_HeadIconWidgetSystem:GetWidgetController(SceneWidgetComponentID)
  if not SceneWidgetComponentID then
    return
  end
  return self.WidgetControllers[SceneWidgetComponentID]
end

function s_CSM_SWM_HeadIconWidgetSystem:MarkWidgetPendingVisible(SceneWidgetComponentID, bVisible)
  if not SceneWidgetComponentID then
    return
  end
  self.PendingUpdateVisibleWidgetCompIDMap[SceneWidgetComponentID] = bVisible
end

function s_CSM_SWM_HeadIconWidgetSystem:GetHeadIconInfo(SceneWidgetComponentID)
  return nil
end

function s_CSM_SWM_HeadIconWidgetSystem:RegisterInteractingObject(InSceneCompID, InteractingObjectHandle)
  assert(InteractingObjectHandle)
  if _SP.SPUtil.TableIsEmpty(self.HeadIconInteractingObjectHandles) then
    self.TimerEvent_IconShowTypeCheck:Continue()
  end
  self.HeadIconInteractingObjectHandles[InSceneCompID] = InteractingObjectHandle
  local InteractingObjectModule = _SP.ModuleManager:GetSubModule("InteractingObjectSubModule")
  InteractingObjectModule:SetNeedTickDistanceToPlayer(InteractingObjectHandle.InteractingObjectInstanceID, true)
end

function s_CSM_SWM_HeadIconWidgetSystem:UnregisterInteractingObject(InSceneCompID)
  local InteractingObjectHandle = self.HeadIconInteractingObjectHandles[InSceneCompID]
  if nil == InteractingObjectHandle then
    return
  end
  local InteractingObjectModule = _SP.ModuleManager:GetSubModule("InteractingObjectSubModule")
  InteractingObjectModule:SetNeedTickDistanceToPlayer(InteractingObjectHandle.InteractingObjectInstanceID, false)
  self.HeadIconInteractingObjectHandles[InSceneCompID] = nil
  if _SP.SPUtil.TableIsEmpty(self.HeadIconInteractingObjectHandles) then
    self.TimerEvent_IconShowTypeCheck:Pause()
  end
end

function s_CSM_SWM_HeadIconWidgetSystem:OnRefreshIconShowType()
  local RoleManager = self.ParentSubModule:GetOtherSubModule("RoleManager")
  local PlayerLocation = RoleManager:GetCharacterTransform().Translation
  local EIconShowType = _SP.CommonEnumType.FunctionalNPCHeadIconShowType
  local IconShowTypeMap = {}
  local HeadIconShowDistance = self.HeadIconConfig.HeadIconShowDistance
  local HeadNameShowDistance = self.HeadIconConfig.HeadNameShowDistance
  local HeadFunctionShowDistance = self.HeadIconConfig.HeadFunctionShowDistance
  for IconCompID, HeadIconInteractingObjectHandle in pairs(self.HeadIconInteractingObjectHandles) do
    local IconShowType = EIconShowType.None
    if HeadIconInteractingObjectHandle:IsInteractingObjectCreated() then
      local DistToPlayer = HeadIconInteractingObjectHandle:GetDistanceToPlayer()
      if HeadFunctionShowDistance > DistToPlayer then
        IconShowType = EIconShowType.All
      elseif HeadNameShowDistance > DistToPlayer then
        IconShowType = EIconShowType.IconAndName
      elseif HeadIconShowDistance > DistToPlayer then
        IconShowType = EIconShowType.IconOnly
      end
    end
    IconShowTypeMap[IconCompID] = IconShowType
  end
  self.OnHeadIconShowTypeChanged:Broadcast(IconShowTypeMap)
end

return s_CSM_SWM_HeadIconWidgetSystem
