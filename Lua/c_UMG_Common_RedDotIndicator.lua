local c_UMG_Common_RedDotIndicator = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_Common_RedDotIndicator:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.WidgetRedDotInfo = {}
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.RedDotWidgetLogicRegisterIdMap = {}
  self.RedDotUpdateChangeDelegateRegisterId = nil
end

function c_UMG_Common_RedDotIndicator:OnUnInitialize()
  self:UnRegisterRedDotActiveChange()
  self:RequestDestroyRedDotWidget()
end

function c_UMG_Common_RedDotIndicator:OnShow()
end

function c_UMG_Common_RedDotIndicator:OnHidden()
end

function c_UMG_Common_RedDotIndicator:AddEntryRedDotInfo(RedDotEnum, WidgetIndex, DynamicId)
  self.WidgetRedDotInfo[RedDotEnum] = self.WidgetRedDotInfo[RedDotEnum] or {}
  self.WidgetRedDotInfo[RedDotEnum][DynamicId] = {EntryWidgetIndex = WidgetIndex, bActive = false}
end

function c_UMG_Common_RedDotIndicator:UpdateRedDot()
  self:_UpdateRedDotActiveIndices(true)
  self:RegisterRedDotActiveChange()
end

function c_UMG_Common_RedDotIndicator:CleanRedDot()
  self:CleanRedDotEntryInfo()
end

function c_UMG_Common_RedDotIndicator:CleanRedDotEntryInfo()
  self:SetRedDotIndices({})
  self.WidgetRedDotInfo = {}
  self:UnRegisterRedDotActiveChange()
end

function c_UMG_Common_RedDotIndicator:_UpdateRedDotActiveIndices(bForceRefresh)
  if not self.RedDotUIModule then
    return
  end
  local RedDotIndexList = {}
  local ActiveRedDotIndexMap = {}
  for RedDotEnum, DynamicIdMap in pairs(self.WidgetRedDotInfo) do
    for DynamicId, ValueInfo in pairs(DynamicIdMap) do
      local EntryWidgetIndex = ValueInfo.EntryWidgetIndex
      if bForceRefresh then
        local bActive = self.RedDotUIModule:IsRedDotActive(RedDotEnum, DynamicId)
        ValueInfo.bActive = bActive
      end
      if ValueInfo.bActive and nil == ActiveRedDotIndexMap[EntryWidgetIndex] then
        table.insert(RedDotIndexList, EntryWidgetIndex)
        ActiveRedDotIndexMap[EntryWidgetIndex] = true
      end
    end
  end
  self:SetRedDotIndices(RedDotIndexList)
end

function c_UMG_Common_RedDotIndicator:SetRedDotIndices(RedDotIndexList)
  if next(RedDotIndexList) ~= nil then
    self:RequestRedDotWidget()
  end
  if self.WidgetBP.SetRedDotIndices then
    self.WidgetBP:SetRedDotIndices(RedDotIndexList)
  end
end

function c_UMG_Common_RedDotIndicator:RegisterRedDotActiveChange()
  if not self.RedDotUIModule then
    return
  end
  if self.RedDotUpdateChangeDelegateRegisterId then
    return
  end
  self.RedDotUpdateChangeDelegateRegisterId = self.RedDotUIModule:RegisterRedDotNodeUpdateChange(self, self._OnRedDotNodeActiveChange)
end

function c_UMG_Common_RedDotIndicator:UnRegisterRedDotActiveChange()
  if not self.RedDotUIModule then
    return
  end
  if not self.RedDotUpdateChangeDelegateRegisterId then
    return
  end
  self.RedDotUIModule:UnRegisterRedDotNodeUpdateChange(self.RedDotUpdateChangeDelegateRegisterId)
  self.RedDotUpdateChangeDelegateRegisterId = nil
end

function c_UMG_Common_RedDotIndicator:_OnRedDotNodeActiveChange()
  self:_UpdateRedDotActiveIndices(true)
end

function c_UMG_Common_RedDotIndicator:RequestRedDotWidget()
  if not self.RedDotUIModule then
    return
  end
  local RedDotWidgetCreateSystem = self.RedDotUIModule:GetSubModuleSystem("RedDotWidgetCreateSystem")
  if RedDotWidgetCreateSystem then
    if self.RedDotWidgetLogicRegisterIdMap.Top == nil then
      local LogicRedDotWidgetRegisterId_Top = RedDotWidgetCreateSystem:RequestIndependentRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotNodeStyle.Normal, self.WidgetBP.UMG_Common_RedDot_Top)
      if LogicRedDotWidgetRegisterId_Top > 0 then
        self.RedDotWidgetLogicRegisterIdMap.Top = LogicRedDotWidgetRegisterId_Top
      end
    end
    if nil == self.RedDotWidgetLogicRegisterIdMap.Bottom then
      local LogicRedDotWidgetRegisterId_Bottom = RedDotWidgetCreateSystem:RequestIndependentRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotNodeStyle.Normal, self.WidgetBP.UMG_Common_RedDot_Bottom)
      if LogicRedDotWidgetRegisterId_Bottom > 0 then
        self.RedDotWidgetLogicRegisterIdMap.Bottom = LogicRedDotWidgetRegisterId_Bottom
      end
    end
  end
end

function c_UMG_Common_RedDotIndicator:RequestDestroyRedDotWidget()
  if not self.RedDotUIModule then
    return
  end
  local RedDotWidgetCreateSystem = self.RedDotUIModule:GetSubModuleSystem("RedDotWidgetCreateSystem")
  if RedDotWidgetCreateSystem then
    for _, LogicRedDotWidgetRegisterId in pairs(self.RedDotWidgetLogicRegisterIdMap) do
      RedDotWidgetCreateSystem:RequestDestroyIndependentRedDotWidget(LogicRedDotWidgetRegisterId)
    end
    self.RedDotWidgetLogicRegisterIdMap = {}
  end
end

return c_UMG_Common_RedDotIndicator
