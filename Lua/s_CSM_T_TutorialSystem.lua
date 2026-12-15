local s_CSM_T_TutorialSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_T_TutorialSystem:OnConstruct(waitingList)
  self.IconLoadWaitingList = nil
  self.IconLoader = nil
end

function s_CSM_T_TutorialSystem:OnInitialize(waitingList)
  local UIGraphicHandBookModule = self.ParentSubModule:GetOtherSubModule("UIGraphicHandBook")
  if not UIGraphicHandBookModule then
    _SP.Logger.LogWarn("c_UMG_Tutorial_Main : UIGraphicHandBookModule is nil")
    return
  end
  local HandBookSystem = UIGraphicHandBookModule:GetSubModuleSystem("HandBook")
  if not HandBookSystem then
    _SP.Logger.LogWarn("c_UMG_Tutorial_Main : HandBookSystem is nil")
    return
  end
  local GuideList = HandBookSystem:GetGraphicGuideList()
  local AssetPath = {}
  for _, guide in pairs(GuideList) do
    for _, v in pairs(guide) do
      local GuideCfg = v.GuideCfg
      for _, GuideStep in pairs(GuideCfg) do
        if GuideStep.GuideIcon and GuideStep.GuideIcon ~= "" then
          AssetPath[#AssetPath + 1] = GuideStep.GuideIcon
        end
      end
    end
  end
  if #AssetPath > 0 then
    self.IconLoadWaitingList = waitingList:RegisterWaitingList("c_UMG_Tutorial_Main")
    self.IconLoader = _SP.UIManager:CreateIconLoader("TutorialSystem")
    self.IconLoader:LoadIconList(AssetPath, self, self.OnLoadGuideIcons)
  end
  self.AudioIdTab = {14033}
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.LoadAudioEventAssetAsync(audioId)
  end
end

function s_CSM_T_TutorialSystem:OnLoadGuideIcons(LoadedTextures)
  if self.IconLoadWaitingList then
    self.IconLoadWaitingList:OnWaitingOver()
    self.IconLoadWaitingList = nil
  end
end

function s_CSM_T_TutorialSystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_T_TutorialSystem:OnActive()
end

function s_CSM_T_TutorialSystem:OnClear(waitingList)
end

function s_CSM_T_TutorialSystem:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.ReleaseAudioEventAsset(audioId)
  end
end

return s_CSM_T_TutorialSystem
