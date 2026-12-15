local s_CSM_CMPUI_CharacterMotivePreviewSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_CMPUI_CharacterMotivePreviewSystem:OnConstruct(waitingList)
end

function s_CSM_CMPUI_CharacterMotivePreviewSystem:OnInitialize(waitingList)
  self:InitData()
end

function s_CSM_CMPUI_CharacterMotivePreviewSystem:InitData()
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.SFT_MotivePreviewUI
  })
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_CSM_WPSEUI_WantedPosterEntranceTeamSystem : PlayerDetailDataModule is nil")
  end
  self.bPreviewMaxLevel = false
  self.CurPreviewItemID = 0
  self.PreviewItemIDList = {}
  self._preview_motive_data_map = {}
  self._max_preview_motive_data_map = {}
end

function s_CSM_CMPUI_CharacterMotivePreviewSystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_CMPUI_CharacterMotivePreviewSystem:OnActive()
end

function s_CSM_CMPUI_CharacterMotivePreviewSystem:OnClear(waitingList)
end

function s_CSM_CMPUI_CharacterMotivePreviewSystem:OnUnInitialize()
end

function s_CSM_CMPUI_CharacterMotivePreviewSystem:OnSystemFunctionActive(Params)
  if Params.ActiveParams and Params.ActiveParams.CharacterMotivePreviewUI and Params.ActiveParams.CharacterMotivePreviewUI.PreviewItemID then
    self.CurPreviewItemID = Params.ActiveParams.CharacterMotivePreviewUI.PreviewItemID
  end
  if Params.ActiveParams and Params.ActiveParams.CharacterMotivePreviewUI and Params.ActiveParams.CharacterMotivePreviewUI.PreviewItemList then
    self.PreviewItemIDList = Params.ActiveParams.CharacterMotivePreviewUI.PreviewItemList
  end
  self.ViewModel:OpenWidget("UMG_CharacterShowPreview_Main")
end

function s_CSM_CMPUI_CharacterMotivePreviewSystem:OnSystemFunctionDeActive(Params, SystemFunctionType)
  self.ViewModel:CloseWidget("UMG_CharacterShowPreview_Main")
end

function s_CSM_CMPUI_CharacterMotivePreviewSystem:GetPreviewItemList()
  return self.PreviewItemIDList
end

function s_CSM_CMPUI_CharacterMotivePreviewSystem:GetMotiveData(itemID, level, refine)
  if not self.PlayerDetailDataModule then
    return nil
  end
  local cache_map, cache_key
  if self.bPreviewMaxLevel then
    cache_map = self._max_preview_motive_data_map
    local preview_refine = refine
    if type(preview_refine) ~= "number" then
      preview_refine = self.PlayerDetailDataModule:GetMotiveMaxRefineByTableID(itemID)
    end
    cache_key = string.format("%s|%s", tostring(itemID), tostring(preview_refine))
    if nil == cache_map[cache_key] then
      cache_map[cache_key] = self.PlayerDetailDataModule:BuildMotiveMaxPreviewData(itemID, preview_refine)
    end
    return cache_map[cache_key]
  end
  cache_map = self._preview_motive_data_map
  cache_key = string.format("%s|%s|%s", tostring(itemID), tostring(level or ""), tostring(refine or ""))
  if nil == cache_map[cache_key] then
    cache_map[cache_key] = self.PlayerDetailDataModule:BuildMotivePreviewData(itemID, level, refine)
  end
  return cache_map[cache_key]
end

function s_CSM_CMPUI_CharacterMotivePreviewSystem:GetMotiveIconPath(itemID, level)
  if not self.PlayerDetailDataModule then
    return nil
  end
  local motive_data = self:GetMotiveData(itemID, level)
  return nil ~= motive_data and motive_data:GetMotiveIconPath() or ""
end

function s_CSM_CMPUI_CharacterMotivePreviewSystem:GetCurPreviewID()
  return self.CurPreviewItemID
end

function s_CSM_CMPUI_CharacterMotivePreviewSystem:SetCurPreviewID(itemID)
  self.CurPreviewItemID = itemID
end

function s_CSM_CMPUI_CharacterMotivePreviewSystem:CloseMotivePreviewFrame()
  if self.HandleProxy then
    self.HandleProxy:TryExitSystem()
    self.HandleProxy = nil
  end
end

function s_CSM_CMPUI_CharacterMotivePreviewSystem:GetIsPreviewMaxLevel()
  return self.bPreviewMaxLevel
end

function s_CSM_CMPUI_CharacterMotivePreviewSystem:SetIsPreviewMaxLevel(bPreviewMaxLevel)
  self.bPreviewMaxLevel = bPreviewMaxLevel
end

function s_CSM_CMPUI_CharacterMotivePreviewSystem:GetMotiveMaxLevelByTableID(itemID)
  if not self.PlayerDetailDataModule then
    return 1
  end
  return self.PlayerDetailDataModule:GetMotiveMaxLevelByTableID(itemID)
end

function s_CSM_CMPUI_CharacterMotivePreviewSystem:GetMotiveMaxRefineByTableID(itemID)
  if not self.PlayerDetailDataModule then
    return 1
  end
  return self.PlayerDetailDataModule:GetMotiveMaxRefineByTableID(itemID)
end

return s_CSM_CMPUI_CharacterMotivePreviewSystem
