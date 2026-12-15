local SM_Common_RedDot = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_RedDot.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_RedDot/SMC_Common_RedDot"):New()
SM_Common_RedDot.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_RedDot/SL_Common_RedDot"):New()

function SM_Common_RedDot:OnConstruct(MainModuleConfig)
end

function SM_Common_RedDot:OnInitialize(MainModuleConfig)
  self.RedDotNetDataSystem = self:GetSubModuleSystem("RedDotNetData")
end

function SM_Common_RedDot:OnUnInitialize()
end

function SM_Common_RedDot:MarkStaticRedDotRead(RedDotConfigId)
  _SP.Logger.LogWithGFrameNumber("SM_Common_RedDot:MarkStaticRedDotRead RedDotConfigId: " .. RedDotConfigId)
  local StaticRedDotConfigIdList = {}
  if _SP.UIManager.UIRedDotManager:IsRedDotActive(RedDotConfigId) then
    StaticRedDotConfigIdList[#StaticRedDotConfigIdList + 1] = RedDotConfigId
    _SP.UIManager.UIRedDotManager:SetRedDotActive(RedDotConfigId, nil, false, "SM_Common_RedDot:MarkStaticRedDotRead")
    self.RedDotNetDataSystem:RequestRedPointMarkRead(StaticRedDotConfigIdList, {})
  end
end

function SM_Common_RedDot:MarkDynamicRedDotRead(RedDotConfigId, DynamicIdList)
  _SP.Logger.LogWithGFrameNumber("SM_Common_RedDot:MarkDynamicRedDotRead RedDotConfigId: " .. RedDotConfigId)
  local DynamicRedDotConfigIdInfoList = {}
  for _, DynamicId in pairs(DynamicIdList) do
    if _SP.UIManager.UIRedDotManager:IsRedDotActive(RedDotConfigId, DynamicId) then
      _SP.UIManager.UIRedDotManager:SetRedDotActive(RedDotConfigId, DynamicId, false, "SM_Common_RedDot:MarkDynamicRedDotRead")
      DynamicRedDotConfigIdInfoList[#DynamicRedDotConfigIdInfoList + 1] = {
        red_point_id = RedDotConfigId,
        bussiness_ids = {DynamicId}
      }
    end
  end
  if next(DynamicRedDotConfigIdInfoList) then
    self.RedDotNetDataSystem:RequestRedPointMarkRead({}, DynamicRedDotConfigIdInfoList)
  end
end

function SM_Common_RedDot:MarkUnlockFeatureSystemFunctionRedDotRead(SystemFunctionType)
  if self.RedDotNetDataSystem then
    _SP.UIManager.UIRedDotManager:UpdateUnlockFeatureRedDot(SystemFunctionType, false)
    local DynamicId = self.RedDotNetDataSystem:GetUnlockFeatureRedDotDynamicId(SystemFunctionType)
    self:MarkDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.UnlockFeature, {DynamicId})
  end
end

return SM_Common_RedDot
