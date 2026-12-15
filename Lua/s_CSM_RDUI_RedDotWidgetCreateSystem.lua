local s_CSM_RDUI_RedDotWidgetCreateSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local WidgetCreateState = {
  Idle = "Idle",
  Loading = "Loading",
  Ready = "Ready",
  Cached = "Cached",
  Cancelled = "Cancelled"
}

function s_CSM_RDUI_RedDotWidgetCreateSystem:OnConstruct()
  self.ControllerIDMap = {}
  self.WidgetStateMap = {}
  self.WidgetTypeParam = {}
  self.WidgetTypeParamHeadIndex = {}
  self.UILoadHandleTable = {}
  self.bUnInitializing = false
end

function s_CSM_RDUI_RedDotWidgetCreateSystem:OnInitialize()
  self.bUnInitializing = false
  self.RedDotWidgetRegisterSystem = self:GetSubModuleOtherSystem("RedDotWidgetRegisterSystem")
end

function s_CSM_RDUI_RedDotWidgetCreateSystem:OnClear(waitingList)
end

function s_CSM_RDUI_RedDotWidgetCreateSystem:OnUnInitialize()
  self.bUnInitializing = true
  for WidgetRegisterId, StyleStateMap in pairs(self.WidgetStateMap) do
    for NodeStyle, StateInfo in pairs(StyleStateMap) do
      StateInfo.DesiredRefCount = 0
      if StateInfo.ControllerId then
        self:_DestroyController(WidgetRegisterId, NodeStyle, StateInfo)
      else
        StateInfo.State = WidgetCreateState.Cancelled
      end
    end
  end
  for _, LoadHandle in pairs(self.UILoadHandleTable) do
    LoadHandle:ReleaseAll()
  end
  self.ControllerIDMap = {}
  self.WidgetStateMap = {}
  self.WidgetTypeParam = {}
  self.WidgetTypeParamHeadIndex = {}
end

function s_CSM_RDUI_RedDotWidgetCreateSystem:GetRedDotWidgetBlueprintPath(RedDotStyleType)
  local WidgetInfo = self.ParentSubModule.SubModuleConfig.RedDotWidgetList[RedDotStyleType]
  return WidgetInfo and WidgetInfo.WidgetPath or nil
end

function s_CSM_RDUI_RedDotWidgetCreateSystem:GetRedDotWidgetControllerPath(RedDotStyleType)
  local WidgetInfo = self.ParentSubModule.SubModuleConfig.RedDotWidgetList[RedDotStyleType]
  return WidgetInfo and WidgetInfo.LuaFile or nil
end

function s_CSM_RDUI_RedDotWidgetCreateSystem:GetRedDotWidgetInfo(RedDotStyleType)
  return self.ParentSubModule.SubModuleConfig.RedDotWidgetList[RedDotStyleType]
end

function s_CSM_RDUI_RedDotWidgetCreateSystem:_GetWidgetState(WidgetRegisterId, NodeStyle, bCreate)
  local StyleStateMap = self.WidgetStateMap[WidgetRegisterId]
  if not StyleStateMap and bCreate then
    StyleStateMap = {}
    self.WidgetStateMap[WidgetRegisterId] = StyleStateMap
  end
  if not StyleStateMap then
    return
  end
  local StateInfo = StyleStateMap[NodeStyle]
  if not StateInfo and bCreate then
    StateInfo = {
      State = WidgetCreateState.Idle,
      ControllerId = nil,
      DesiredRefCount = 0
    }
    StyleStateMap[NodeStyle] = StateInfo
  end
  return StateInfo
end

function s_CSM_RDUI_RedDotWidgetCreateSystem:GetController(WidgetRegisterId, NodeStyle)
  local StateInfo = self:_GetWidgetState(WidgetRegisterId, NodeStyle, false)
  if not StateInfo or not StateInfo.ControllerId then
    return
  end
  return self.ParentSubModule:GetViewModel():GetWidgetLuaObjectByID(StateInfo.ControllerId)
end

function s_CSM_RDUI_RedDotWidgetCreateSystem:_DestroyController(WidgetRegisterId, NodeStyle, StateInfo)
  if StateInfo.ControllerId then
    local LoadHandle = self.UILoadHandleTable[NodeStyle]
    if LoadHandle then
      LoadHandle:DestroyWidget(StateInfo.ControllerId)
    end
  end
  StateInfo.ControllerId = nil
  StateInfo.State = WidgetCreateState.Idle
  if self.ControllerIDMap[WidgetRegisterId] then
    self.ControllerIDMap[WidgetRegisterId][NodeStyle] = nil
    if not next(self.ControllerIDMap[WidgetRegisterId]) then
      self.ControllerIDMap[WidgetRegisterId] = nil
    end
  end
end

function s_CSM_RDUI_RedDotWidgetCreateSystem:MarkDestroyBeforeCreate(WidgetRegisterId, NodeStyle)
  self:RequestReleaseRedDotWidget(WidgetRegisterId, NodeStyle)
end

function s_CSM_RDUI_RedDotWidgetCreateSystem:RequestReleaseRedDotWidget(WidgetRegisterId, NodeStyle)
  if not NodeStyle or NodeStyle == _SP.DataManager.DataEnumTypeConfig.RedDotNodeStyle.None then
    return
  end
  local StateInfo = self:_GetWidgetState(WidgetRegisterId, NodeStyle, false)
  if not StateInfo or StateInfo.DesiredRefCount <= 0 then
    return
  end
  StateInfo.DesiredRefCount = StateInfo.DesiredRefCount - 1
  if StateInfo.State == WidgetCreateState.Ready then
    _SP.UIManager.UIManager.RedDotWidgetManager:RemoveRedDotContainerUserWidgetStyle(WidgetRegisterId, NodeStyle)
    if 0 == StateInfo.DesiredRefCount then
      StateInfo.State = WidgetCreateState.Cached
    end
  elseif 0 == StateInfo.DesiredRefCount then
    StateInfo.State = WidgetCreateState.Cancelled
  end
end

function s_CSM_RDUI_RedDotWidgetCreateSystem:RequestDestroyRedDotWidget(WidgetRegisterId)
  _SP.UIManager:UILog("s_CSM_RDUI_RedDotWidgetCreateSystem:RequestDestroyRedDotWidget WidgetRegisterId:%q", WidgetRegisterId)
  local StyleStateMap = self.WidgetStateMap[WidgetRegisterId]
  if not StyleStateMap then
    return
  end
  for NodeStyle, StateInfo in pairs(StyleStateMap) do
    StateInfo.DesiredRefCount = 0
    if StateInfo.ControllerId then
      self:_DestroyController(WidgetRegisterId, NodeStyle, StateInfo)
    elseif StateInfo.State == WidgetCreateState.Loading then
      StateInfo.State = WidgetCreateState.Cancelled
    end
  end
  self.WidgetStateMap[WidgetRegisterId] = nil
end

function s_CSM_RDUI_RedDotWidgetCreateSystem:OnRedDotWidgetDestroyUIBlueprint(WidgetRegisterId)
  self:RequestDestroyRedDotWidget(WidgetRegisterId)
end

function s_CSM_RDUI_RedDotWidgetCreateSystem:RequestRedDotWidgetUIBlueprint(WidgetRegisterId, NodeStyle)
  _SP.UIManager:UILog("s_CSM_RDUI_RedDotWidgetCreateSystem:RequestRedDotWidgetUIBlueprint WidgetComponentID : %q", WidgetRegisterId)
  if not (not self.bUnInitializing and NodeStyle) or NodeStyle == _SP.DataManager.DataEnumTypeConfig.RedDotNodeStyle.None then
    return
  end
  local StateInfo = self:_GetWidgetState(WidgetRegisterId, NodeStyle, true)
  StateInfo.DesiredRefCount = StateInfo.DesiredRefCount + 1
  if StateInfo.State == WidgetCreateState.Ready or StateInfo.State == WidgetCreateState.Cached then
    local Widget = self.ParentSubModule:GetViewModel():GetWidgetBlueprintObjectByID(StateInfo.ControllerId)
    if Widget then
      self.RedDotWidgetRegisterSystem:OnRedDotWidgetCreateOver(WidgetRegisterId, Widget, NodeStyle)
      StateInfo.State = WidgetCreateState.Ready
      return
    end
    self:_DestroyController(WidgetRegisterId, NodeStyle, StateInfo)
  elseif StateInfo.State == WidgetCreateState.Loading then
    return
  elseif StateInfo.State == WidgetCreateState.Cancelled then
    StateInfo.State = WidgetCreateState.Loading
    return
  end
  self:CreateWidgetByLoaderHandle(NodeStyle, WidgetRegisterId, StateInfo)
end

function s_CSM_RDUI_RedDotWidgetCreateSystem:CreateWidgetByLoaderHandle(NodeStyle, WidgetRegisterId, StateInfo)
  local UILoadHandle = self.UILoadHandleTable[NodeStyle]
  if not UILoadHandle then
    local WidgetTypeInfo = self:GetRedDotWidgetInfo(NodeStyle)
    if not WidgetTypeInfo then
      StateInfo.State = WidgetCreateState.Idle
      StateInfo.DesiredRefCount = 0
      _SP.Logger.LogError("s_CSM_RDUI_RedDotWidgetCreateSystem: missing widget config for NodeStyle: %s", tostring(NodeStyle))
      return
    end
    local WidgetTypeTbl = {WidgetTypeInfo}
    UILoadHandle = _SP.UIManager:RequestUILoadHandle(WidgetTypeTbl, self.ParentSubModule, NodeStyle)
    UILoadHandle:SetAutoInitializeController(false)
    UILoadHandle:BindWidgetCreatedEvent(self, self.OnLoaderHandleWidgetCreated, WidgetTypeInfo.WidgetPath, NodeStyle)
    self.UILoadHandleTable[NodeStyle] = UILoadHandle
  end
  local ParamQueue = self.WidgetTypeParam[NodeStyle]
  if not ParamQueue then
    ParamQueue = {}
    self.WidgetTypeParam[NodeStyle] = ParamQueue
    self.WidgetTypeParamHeadIndex[NodeStyle] = 1
  end
  ParamQueue[#ParamQueue + 1] = WidgetRegisterId
  StateInfo.State = WidgetCreateState.Loading
  if not UILoadHandle:IsLoaded() then
    UILoadHandle:LoadWidget()
  end
  UILoadHandle:CreateWidget()
end

function s_CSM_RDUI_RedDotWidgetCreateSystem:_PopPendingWidgetRegisterId(NodeStyle)
  local ParamQueue = self.WidgetTypeParam[NodeStyle]
  local HeadIndex = self.WidgetTypeParamHeadIndex[NodeStyle] or 1
  if not ParamQueue or not ParamQueue[HeadIndex] then
    return
  end
  local QueueLength = #ParamQueue
  local WidgetRegisterId = ParamQueue[HeadIndex]
  HeadIndex = HeadIndex + 1
  if QueueLength < HeadIndex then
    self.WidgetTypeParam[NodeStyle] = {}
    self.WidgetTypeParamHeadIndex[NodeStyle] = 1
  else
    self.WidgetTypeParamHeadIndex[NodeStyle] = HeadIndex
  end
  return WidgetRegisterId
end

function s_CSM_RDUI_RedDotWidgetCreateSystem:OnLoaderHandleWidgetCreated(ControllerIDList, WidgetPath, NodeStyle)
  local LoadHandle = self.UILoadHandleTable[NodeStyle]
  for Index = 1, #ControllerIDList do
    local ControllerId = ControllerIDList[Index]
    local WidgetRegisterId = self:_PopPendingWidgetRegisterId(NodeStyle)
    local StateInfo = WidgetRegisterId and self:_GetWidgetState(WidgetRegisterId, NodeStyle, false) or nil
    if not (not self.bUnInitializing and StateInfo) or StateInfo.State == WidgetCreateState.Cancelled or StateInfo.DesiredRefCount <= 0 then
      if LoadHandle then
        LoadHandle:DestroyWidget(ControllerId)
      end
      if StateInfo then
        StateInfo.ControllerId = nil
        StateInfo.State = WidgetCreateState.Idle
      end
    else
      local ViewModel = self.ParentSubModule:GetViewModel()
      local Controller = ViewModel:GetWidgetLuaObjectByID(ControllerId)
      local Widget = ViewModel:GetWidgetBlueprintObjectByID(ControllerId)
      if not Controller or not Widget then
        if LoadHandle then
          LoadHandle:DestroyWidget(ControllerId)
        end
        StateInfo.State = WidgetCreateState.Idle
        StateInfo.DesiredRefCount = 0
      else
        Controller.WidgetComponentID = WidgetRegisterId
        Controller.NodeStyleType = NodeStyle
        Controller:OnInitialize_ControllerBase()
        Controller:OnShow()
        StateInfo.ControllerId = ControllerId
        StateInfo.State = WidgetCreateState.Ready
        self.ControllerIDMap[WidgetRegisterId] = self.ControllerIDMap[WidgetRegisterId] or {}
        self.ControllerIDMap[WidgetRegisterId][NodeStyle] = ControllerId
        for RefIndex = 1, StateInfo.DesiredRefCount do
          self.RedDotWidgetRegisterSystem:OnRedDotWidgetCreateOver(WidgetRegisterId, Widget, NodeStyle)
        end
      end
    end
  end
end

function s_CSM_RDUI_RedDotWidgetCreateSystem:OnLoaderHandleWidgetClassLoaded()
end

function s_CSM_RDUI_RedDotWidgetCreateSystem:RequestIndependentRedDotWidget(RedDotStyle, RedDotParentWidget)
  local LogicWidgetRegisterId = _SP.UIManager.UIManager.RedDotWidgetManager:RegisterRedDotContainerUserWidget(RedDotParentWidget)
  if LogicWidgetRegisterId < 0 then
    return LogicWidgetRegisterId
  end
  self:RequestRedDotWidgetUIBlueprint(LogicWidgetRegisterId, RedDotStyle)
  return LogicWidgetRegisterId
end

function s_CSM_RDUI_RedDotWidgetCreateSystem:RequestDestroyIndependentRedDotWidget(LogicWidgetRegisterId)
  self:RequestDestroyRedDotWidget(LogicWidgetRegisterId)
  _SP.UIManager.UIManager.RedDotWidgetManager:UnRegisterRedDotContainerUserWidget(LogicWidgetRegisterId)
end

return s_CSM_RDUI_RedDotWidgetCreateSystem
