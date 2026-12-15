local s_CSM_SSB_RedDot = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_SSB_RedDot:OnConstruct()
  self._RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self._DataUpdateBindID = nil
end

function s_CSM_SSB_RedDot:OnInitialize()
  local System = self:_GetSystem()
  self._DataUpdateBindID = System:RegisterDataUpdateDelegate(self, self._OnDataUpdate)
  for ActivityID in pairs(System.DataMap) do
    self:_RefreshFirstFree(ActivityID)
  end
end

function s_CSM_SSB_RedDot:OnUnInitialize()
  if self._DataUpdateBindID then
    self:_GetSystem():UnRegisterDataUpdateDelegate(self._DataUpdateBindID)
    self._DataUpdateBindID = nil
  end
end

function s_CSM_SSB_RedDot:_GetSystem()
  return self:GetSubModuleOtherSystem("SkinBlindBox")
end

function s_CSM_SSB_RedDot:_OnDataUpdate(ActivityID)
  self:_RefreshFirstFree(ActivityID)
end

function s_CSM_SSB_RedDot:_RefreshFirstFree(ActivityID)
  if not self._RedDotUIModule then
    return
  end
  local RedDotClientConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  self._RedDotUIModule:AddMultiLayerDynamicRedDotNode({
    {
      RedDotConfigType = RedDotClientConfigType.ActivityCenter_Tab_Normal_Client,
      DynamicId = ActivityID
    },
    {
      RedDotConfigType = RedDotClientConfigType.ActivitySkinBlindBox_FirstFree,
      DynamicId = ActivityID
    }
  })
  self._RedDotUIModule:SetRedDotActive(RedDotClientConfigType.ActivitySkinBlindBox_FirstFree, ActivityID, self:_GetSystem():IsFirstFree(ActivityID), "SkinBlindBox_FirstFree")
end

return s_CSM_SSB_RedDot
