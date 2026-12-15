local SM_Common_RedDotUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_RedDotUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_RedDotUI/SMC_Common_RedDotUI"):New()
SM_Common_RedDotUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_RedDotUI/SL_Common_RedDotUI"):New()

function SM_Common_RedDotUI:OnConstruct(MainModuleConfig)
  self.MarkReadNoNetDebugMode = false
end

function SM_Common_RedDotUI:OnInitialize(MainModuleConfig)
  _SP.UIManager.UIRedDotManager:InitRedDotFromTableConfig()
  self.RedDotWidgetRegisterSystem = self:GetSubModuleSystem("RedDotWidgetRegisterSystem")
  self.RedDotWidgetCreateSystem = self:GetSubModuleSystem("RedDotWidgetCreateSystem")
end

function SM_Common_RedDotUI:OnUnInitialize()
end

function SM_Common_RedDotUI:RegisterRedDotWidget(RedDotConfigId, RedDotParentWidget, DynamicId)
  if not RedDotConfigId or not RedDotParentWidget then
    return
  end
  local RegisterId = self.RedDotWidgetRegisterSystem:RegisterRedDotWidget(RedDotConfigId, RedDotParentWidget, DynamicId)
  return RegisterId
end

function SM_Common_RedDotUI:UnRegisterRedDotWidgetByRegisterID(RegisterId)
  if nil == RegisterId then
    return
  end
  self.RedDotWidgetRegisterSystem:UnRegisterRedDotWidgetByRegisterId(RegisterId)
end

function SM_Common_RedDotUI:SetRedDotActive(RedDotConfigId, DynamicId, bActive, LogReason)
  _SP.UIManager.UIRedDotManager:SetRedDotActive(RedDotConfigId, DynamicId, bActive, LogReason)
end

function SM_Common_RedDotUI:SetRedDotActiveCount(RedDotConfigId, DynamicId, Count, LogReason)
  _SP.UIManager.UIRedDotManager:SetRedDotCount(RedDotConfigId, DynamicId, Count)
end

function SM_Common_RedDotUI:MarkStaticRedDotRead(RedDotConfigId)
  if not _SP.NetWork:IsNetMode() or self.MarkReadNoNetDebugMode then
    self:SetRedDotActive(RedDotConfigId, nil, false, "SM_Common_RedDotUI:MarkStaticRedDotRead Not NetMode")
    return
  end
  local SubModule_RedDot = self:GetOtherSubModule("RedDot")
  if SubModule_RedDot then
    SubModule_RedDot:MarkStaticRedDotRead(RedDotConfigId)
  end
end

function SM_Common_RedDotUI:MarkDynamicRedDotRead(RedDotConfigId, DynamicIdList)
  if not next(DynamicIdList) then
    return
  end
  if not _SP.NetWork:IsNetMode() or self.MarkReadNoNetDebugMode then
    for _, DynamicId in pairs(DynamicIdList) do
      self:SetRedDotActive(RedDotConfigId, DynamicId, false, "SM_Common_RedDotUI:MarkDynamicRedDotRead Not NetMode")
    end
    return
  end
  local SubModule_RedDot = self:GetOtherSubModule("RedDot")
  if SubModule_RedDot then
    SubModule_RedDot:MarkDynamicRedDotRead(RedDotConfigId, DynamicIdList)
  end
end

function SM_Common_RedDotUI:MarkAllDynamicRedDotRead(RedDotConfigId, ParentDynamicId)
  local DynamicIdList = _SP.UIManager.UIRedDotManager:GetDynamicIdListInRedDotConfigId(RedDotConfigId, ParentDynamicId)
  self:MarkDynamicRedDotRead(RedDotConfigId, DynamicIdList)
end

function SM_Common_RedDotUI:AddMultiLayerDynamicRedDotNode(DynamicInfos)
  _SP.UIManager.UIRedDotManager:AddMultiLayerDynamicRedDotNode(DynamicInfos)
end

function SM_Common_RedDotUI:RemoveAllDynamicRedDot(RedDotConfigId)
  _SP.UIManager.UIRedDotManager:RemoveAllDynamicRedDot(RedDotConfigId)
end

function SM_Common_RedDotUI:RemoveAllDynamicRedDotIDData(RedDotConfigId)
  _SP.UIManager.UIRedDotManager:RemoveAllDynamicRedDotIDData(RedDotConfigId)
end

function SM_Common_RedDotUI:IsRedDotActive(RedDotConfigId, DynamicId)
  return _SP.UIManager.UIRedDotManager:IsRedDotActive(RedDotConfigId, DynamicId)
end

function SM_Common_RedDotUI:GetRedDotActiveDynamicIdList(RedDotConfigId)
  return _SP.UIManager.UIRedDotManager:GetRedDotActiveDynamicIdList(RedDotConfigId)
end

function SM_Common_RedDotUI:AddDynamicRedDotNode(RedDotConfigId, DynamicId)
  _SP.UIManager.UIRedDotManager:AddDynamicRedDotNode(RedDotConfigId, DynamicId)
end

function SM_Common_RedDotUI:DisableRedDot(RedDotConfigId, DynamicId)
  _SP.UIManager.UIRedDotManager:DisableRedDot(RedDotConfigId, DynamicId)
end

function SM_Common_RedDotUI:RestoreDisabledRedDot(RedDotConfigId, DynamicId)
  _SP.UIManager.UIRedDotManager:RestoreDisabledRedDot(RedDotConfigId, DynamicId)
end

function SM_Common_RedDotUI:MarkUnlockFeatureSystemFunctionRedDotRead(SystemFunctionType)
  local SubModule_RedDot = self:GetOtherSubModule("RedDot")
  if SubModule_RedDot then
    SubModule_RedDot:MarkUnlockFeatureSystemFunctionRedDotRead(SystemFunctionType)
  end
end

function SM_Common_RedDotUI:GetWidgetRegisterId(RegisterId)
  if self.RedDotWidgetRegisterSystem then
    return self.RedDotWidgetRegisterSystem:GetWidgetRegisterId(RegisterId)
  end
end

function SM_Common_RedDotUI:GetControllerByWidgetRegisterId(WidgetRegisterId, NodeStyle)
  if self.RedDotWidgetCreateSystem then
    return self.RedDotWidgetCreateSystem:GetController(WidgetRegisterId, NodeStyle)
  end
end

function SM_Common_RedDotUI:RegisterRedDotNodeActiveChange(LuaObject, CallBack)
  return _SP.UIManager.UIRedDotManager:RegisterRedDotNodeActiveChange(LuaObject, CallBack)
end

function SM_Common_RedDotUI:UnRegisterRedDotNodeActiveChange(RegisterId)
  _SP.UIManager.UIRedDotManager:UnRegisterRedDotNodeActiveChange(RegisterId)
end

function SM_Common_RedDotUI:RegisterRedDotNodeUpdateChange(LuaObject, CallBack)
  return _SP.UIManager.UIRedDotManager:RegisterRedDotNodeUpdateChange(LuaObject, CallBack)
end

function SM_Common_RedDotUI:UnRegisterRedDotNodeUpdateChange(RegisterId)
  _SP.UIManager.UIRedDotManager:UnRegisterRedDotNodeUpdateChange(RegisterId)
end

function SM_Common_RedDotUI:GetRedDotNodeCurrentStyleByRedDotEnum(RedDotClientConfigEnum)
  return _SP.UIManager.UIRedDotManager:GetRedDotNodeCurrentStyleByRedDotEnum(RedDotClientConfigEnum)
end

function SM_Common_RedDotUI:RequestIndependentRedDotWidget(RedDotStyle, RedDotParentWidget)
  if self.RedDotWidgetCreateSystem then
    return self.RedDotWidgetCreateSystem:RequestIndependentRedDotWidget(RedDotStyle, RedDotParentWidget)
  end
end

function SM_Common_RedDotUI:RequestDestroyIndependentRedDotWidget(LogicWidgetRegisterId)
  if self.RedDotWidgetCreateSystem then
    self.RedDotWidgetCreateSystem:RequestDestroyIndependentRedDotWidget(LogicWidgetRegisterId)
  end
end

function SM_Common_RedDotUI:RegisterTimedItemRedDotWidgetCreateOver(LuaObject, CallBack)
  return self.RedDotWidgetRegisterSystem:RegisterTimedItemRedDotWidgetCreateOver(LuaObject, CallBack)
end

function SM_Common_RedDotUI:UnRegisterTimedItemRedDotWidgetCreateOver(RegisterId)
  self.RedDotWidgetRegisterSystem:UnRegisterTimedItemRedDotWidgetCreateOver(RegisterId)
end

function SM_Common_RedDotUI:IsAnyRedDotActiveBySystemFunctionType(SystemFunctionType)
  return _SP.UIManager.UIRedDotManager:IsAnyRedDotActiveBySystemFunctionType(SystemFunctionType)
end

function SM_Common_RedDotUI:NeedAutoTickSystem()
end

return SM_Common_RedDotUI
