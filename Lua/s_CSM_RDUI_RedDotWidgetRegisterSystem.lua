local s_CSM_RDUI_RedDotWidgetRegisterSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_RDUI_RedDotWidgetRegisterSystem:OnConstruct()
end

function s_CSM_RDUI_RedDotWidgetRegisterSystem:OnInitialize()
  self.StyleChangeIdToLogicWidgetRegisterId = {}
  self.LogicWidgetRegisterIdToStyleChangeId = {}
  self.LogicWidgetRegisterIdToWidgetName = {}
  self.NextRegisterId = 1
  self.RegisterInfoList = {}
  self.OnTimedItemRedDotWidgetCreateOverDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.RedDotWidgetCreateSystem = self:GetSubModuleOtherSystem("RedDotWidgetCreateSystem")
  self.StyleUpdateCallBackHandle = _SP.UIManager.UIRedDotManager:RegisterRedDotNodeWidgetStyleUpdateCallBack(self, self.OnRedDotNodeStyleUpdate)
  self.StyleClearCallBackHandle = _SP.UIManager.UIRedDotManager:RegisterRedDotNodeWidgetStyleClearCallBack(self, self.OnRedDotNodeStyleClear)
  self.NumberCountChangeCallBackHandle = _SP.UIManager.UIRedDotManager:RegisterRedDotNodeWidgetNumberCountChangeCallBack(self, self.OnRedDotNodeNumberCountChange)
end

function s_CSM_RDUI_RedDotWidgetRegisterSystem:OnUnInitialize()
  if self.StyleUpdateCallBackHandle then
    _SP.UIManager.UIRedDotManager:UnRegisterRedDotNodeWidgetStyleUpdateCallBack(self.StyleUpdateCallBackHandle)
    self.StyleUpdateCallBackHandle = nil
  end
  if self.StyleClearCallBackHandle then
    _SP.UIManager.UIRedDotManager:UnRegisterRedDotNodeWidgetStyleClearEventCallBack(self.StyleClearCallBackHandle)
    self.StyleClearCallBackHandle = nil
  end
  if self.NumberCountChangeCallBackHandle then
    _SP.UIManager.UIRedDotManager:UnRegisterRedDotNodeWidgetNumberCountChangeCallBack(self.NumberCountChangeCallBackHandle)
    self.NumberCountChangeCallBackHandle = nil
  end
  for LogicWidgetRegisterId, _ in pairs(self.LogicWidgetRegisterIdToStyleChangeId) do
    self.RedDotWidgetCreateSystem:RequestDestroyRedDotWidget(LogicWidgetRegisterId)
    _SP.UIManager.UIManager.RedDotWidgetManager:UnRegisterRedDotContainerUserWidget(LogicWidgetRegisterId)
  end
  self.StyleChangeIdToLogicWidgetRegisterId = {}
  self.LogicWidgetRegisterIdToStyleChangeId = {}
  self.LogicWidgetRegisterIdToWidgetName = {}
  self.RegisterInfoList = {}
end

function s_CSM_RDUI_RedDotWidgetRegisterSystem:RegisterRedDotWidget(RedDotConfigId, RedDotParentWidget, DynamicId)
  if nil == RedDotParentWidget then
    return
  end
  if DynamicId then
    _SP.UIManager.UIRedDotManager:AddDynamicRedDotNode(RedDotConfigId, DynamicId)
  end
  local StyleChangeId, NodeStyle = _SP.UIManager.UIRedDotManager:GetRedDotNodeStyleChangeId(RedDotConfigId, DynamicId)
  if not StyleChangeId then
    return
  end
  local RegisterId = self:_RegisterRedDotWidgetToWidgetManager(StyleChangeId, NodeStyle, RedDotParentWidget)
  if not RegisterId then
    _SP.UIManager.UIRedDotManager:RedDotLogWarning("RegisterRedDotContainerUserWidget failed, Wrong UserWidget BaseClass. RedDotConfigId: %s DynamicId: %s", RedDotConfigId, DynamicId)
  end
  return RegisterId
end

function s_CSM_RDUI_RedDotWidgetRegisterSystem:_RegisterRedDotWidgetToWidgetManager(StyleChangeId, NodeStyle, RedDotParentWidget)
  if nil == RedDotParentWidget then
    return
  end
  local LogicWidgetRegisterId = _SP.UIManager.UIManager.RedDotWidgetManager:RegisterRedDotContainerUserWidget(RedDotParentWidget)
  if LogicWidgetRegisterId < 0 then
    return
  end
  local RegisterId = self.NextRegisterId
  self.NextRegisterId = self.NextRegisterId + 1
  self.RegisterInfoList[RegisterId] = {StyleChangeId = StyleChangeId, LogicWidgetRegisterId = LogicWidgetRegisterId}
  local StyleChangeIdMap = self.LogicWidgetRegisterIdToStyleChangeId[LogicWidgetRegisterId]
  if not StyleChangeIdMap then
    StyleChangeIdMap = {}
    self.LogicWidgetRegisterIdToStyleChangeId[LogicWidgetRegisterId] = StyleChangeIdMap
  end
  local OldRefCount = StyleChangeIdMap[StyleChangeId] or 0
  StyleChangeIdMap[StyleChangeId] = OldRefCount + 1
  local LogicWidgetMap = self.StyleChangeIdToLogicWidgetRegisterId[StyleChangeId]
  if not LogicWidgetMap then
    LogicWidgetMap = {}
    self.StyleChangeIdToLogicWidgetRegisterId[StyleChangeId] = LogicWidgetMap
  end
  LogicWidgetMap[LogicWidgetRegisterId] = OldRefCount + 1
  if 0 == OldRefCount and NodeStyle ~= _SP.DataManager.DataEnumTypeConfig.RedDotNodeStyle.None then
    self.RedDotWidgetCreateSystem:RequestRedDotWidgetUIBlueprint(LogicWidgetRegisterId, NodeStyle)
  end
  return RegisterId
end

function s_CSM_RDUI_RedDotWidgetRegisterSystem:UnRegisterRedDotWidgetByRegisterId(RegisterId)
  local RegisterInfo = self.RegisterInfoList[RegisterId]
  if not RegisterInfo then
    return
  end
  self.RegisterInfoList[RegisterId] = nil
  local LogicWidgetRegisterId = RegisterInfo.LogicWidgetRegisterId
  local StyleChangeId = RegisterInfo.StyleChangeId
  local StyleChangeIdMap = self.LogicWidgetRegisterIdToStyleChangeId[LogicWidgetRegisterId]
  local OldRefCount = StyleChangeIdMap and StyleChangeIdMap[StyleChangeId] or 0
  if OldRefCount <= 0 then
    return
  end
  local NewRefCount = OldRefCount - 1
  if NewRefCount > 0 then
    StyleChangeIdMap[StyleChangeId] = NewRefCount
    self.StyleChangeIdToLogicWidgetRegisterId[StyleChangeId][LogicWidgetRegisterId] = NewRefCount
    return
  end
  StyleChangeIdMap[StyleChangeId] = nil
  local LogicWidgetMap = self.StyleChangeIdToLogicWidgetRegisterId[StyleChangeId]
  if LogicWidgetMap then
    LogicWidgetMap[LogicWidgetRegisterId] = nil
    if not next(LogicWidgetMap) then
      self.StyleChangeIdToLogicWidgetRegisterId[StyleChangeId] = nil
    end
  end
  local NodeStyle = _SP.UIManager.UIRedDotManager:GetRedDotNodeStyleByStyleChangeId(StyleChangeId)
  if NodeStyle ~= _SP.DataManager.DataEnumTypeConfig.RedDotNodeStyle.None then
    self.RedDotWidgetCreateSystem:RequestReleaseRedDotWidget(LogicWidgetRegisterId, NodeStyle)
  end
  if not next(StyleChangeIdMap) then
    self.LogicWidgetRegisterIdToStyleChangeId[LogicWidgetRegisterId] = nil
    self.LogicWidgetRegisterIdToWidgetName[LogicWidgetRegisterId] = nil
    self.RedDotWidgetCreateSystem:RequestDestroyRedDotWidget(LogicWidgetRegisterId)
    _SP.UIManager.UIManager.RedDotWidgetManager:UnRegisterRedDotContainerUserWidget(LogicWidgetRegisterId)
  end
end

function s_CSM_RDUI_RedDotWidgetRegisterSystem:GetWidgetRegisterId(RegisterId)
  local RegisterInfo = self.RegisterInfoList[RegisterId]
  return RegisterInfo and RegisterInfo.LogicWidgetRegisterId or nil
end

function s_CSM_RDUI_RedDotWidgetRegisterSystem:_GetContainerNumberCount(LogicWidgetRegisterId)
  local StyleChangeIdMap = self.LogicWidgetRegisterIdToStyleChangeId[LogicWidgetRegisterId]
  if not StyleChangeIdMap then
    return 0
  end
  local NumberStyle = _SP.DataManager.DataEnumTypeConfig.RedDotNodeStyle.Number
  local NumberCount = 0
  for StyleChangeId, _ in pairs(StyleChangeIdMap) do
    if _SP.UIManager.UIRedDotManager:GetRedDotNodeStyleByStyleChangeId(StyleChangeId) == NumberStyle then
      NumberCount = NumberCount + _SP.UIManager.UIRedDotManager:GetRedDotNumberCountByStyleChangeId(StyleChangeId)
    end
  end
  return NumberCount
end

function s_CSM_RDUI_RedDotWidgetRegisterSystem:_RefreshNumberCount(LogicWidgetRegisterId)
  local NumberStyle = _SP.DataManager.DataEnumTypeConfig.RedDotNodeStyle.Number
  local Controller = self.RedDotWidgetCreateSystem:GetController(LogicWidgetRegisterId, NumberStyle)
  if Controller then
    Controller:UpdateNumberText(self:_GetContainerNumberCount(LogicWidgetRegisterId))
  end
end

function s_CSM_RDUI_RedDotWidgetRegisterSystem:OnRedDotWidgetCreateOver(LogicWidgetRegisterId, Widget, NodeStyle)
  if NodeStyle == _SP.DataManager.DataEnumTypeConfig.RedDotNodeStyle.None then
    return
  end
  if NodeStyle == _SP.DataManager.DataEnumTypeConfig.RedDotNodeStyle.TimedItem_HighPriority or NodeStyle == _SP.DataManager.DataEnumTypeConfig.RedDotNodeStyle.TimedItem_MediumPriority or NodeStyle == _SP.DataManager.DataEnumTypeConfig.RedDotNodeStyle.TimedItem_LowPriority then
    self.OnTimedItemRedDotWidgetCreateOverDelegate:Broadcast(LogicWidgetRegisterId, NodeStyle)
  end
  _SP.UIManager.UIManager.RedDotWidgetManager:OnRedDotVisualBaseWidgetCreateOver(LogicWidgetRegisterId, NodeStyle, Widget)
  if NodeStyle == _SP.DataManager.DataEnumTypeConfig.RedDotNodeStyle.Number then
    self:_RefreshNumberCount(LogicWidgetRegisterId)
  end
end

function s_CSM_RDUI_RedDotWidgetRegisterSystem:OnRedDotNodeStyleClear(StyleChangeId, OldNodeStyle)
  local LogicWidgetMap = self.StyleChangeIdToLogicWidgetRegisterId[StyleChangeId]
  if not LogicWidgetMap then
    return
  end
  for LogicWidgetRegisterId, _ in pairs(LogicWidgetMap) do
    self.RedDotWidgetCreateSystem:RequestReleaseRedDotWidget(LogicWidgetRegisterId, OldNodeStyle)
  end
end

function s_CSM_RDUI_RedDotWidgetRegisterSystem:OnRedDotNodeStyleUpdate(StyleChangeId, OldNodeStyle, NodeStyle)
  local LogicWidgetMap = self.StyleChangeIdToLogicWidgetRegisterId[StyleChangeId]
  if not LogicWidgetMap then
    return
  end
  for LogicWidgetRegisterId, _ in pairs(LogicWidgetMap) do
    if OldNodeStyle ~= _SP.DataManager.DataEnumTypeConfig.RedDotNodeStyle.None then
      self.RedDotWidgetCreateSystem:RequestReleaseRedDotWidget(LogicWidgetRegisterId, OldNodeStyle)
    end
    self.RedDotWidgetCreateSystem:RequestRedDotWidgetUIBlueprint(LogicWidgetRegisterId, NodeStyle)
  end
end

function s_CSM_RDUI_RedDotWidgetRegisterSystem:OnRedDotNodeNumberCountChange(StyleChangeId, OldNumberCount, NumberCount)
  local LogicWidgetMap = self.StyleChangeIdToLogicWidgetRegisterId[StyleChangeId]
  if not LogicWidgetMap then
    return
  end
  for LogicWidgetRegisterId, _ in pairs(LogicWidgetMap) do
    self:_RefreshNumberCount(LogicWidgetRegisterId)
  end
end

function s_CSM_RDUI_RedDotWidgetRegisterSystem:IsRedDotNodeWidgetRegistered(StyleChangeId)
  local LogicWidgetMap = self.StyleChangeIdToLogicWidgetRegisterId[StyleChangeId]
  return nil ~= LogicWidgetMap and nil ~= next(LogicWidgetMap)
end

function s_CSM_RDUI_RedDotWidgetRegisterSystem:RegisterTimedItemRedDotWidgetCreateOver(LuaObject, CallBack)
  return self.OnTimedItemRedDotWidgetCreateOverDelegate:Register(LuaObject, CallBack)
end

function s_CSM_RDUI_RedDotWidgetRegisterSystem:UnRegisterTimedItemRedDotWidgetCreateOver(RegisterId)
  self.OnTimedItemRedDotWidgetCreateOverDelegate:UnRegister(RegisterId)
end

function s_CSM_RDUI_RedDotWidgetRegisterSystem:GetLogicWidgetRegisterIdListByStyleChangeId(StyleChangeId)
  return self.StyleChangeIdToLogicWidgetRegisterId[StyleChangeId] or {}
end

function s_CSM_RDUI_RedDotWidgetRegisterSystem:GetRegisterWidgetNameByLogicWidgetRegisterId(LogicWidgetRegisterId)
  return self.LogicWidgetRegisterIdToWidgetName[LogicWidgetRegisterId] or "nil"
end

return s_CSM_RDUI_RedDotWidgetRegisterSystem
