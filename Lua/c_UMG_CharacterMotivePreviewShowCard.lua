local c_UMG_CharacterMotivePreviewShowCard = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterMotivePreviewShowCard:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.PreviewSystem = self.ParentSubModule.SubSystems.CharacterMotivePreviewSystem
end

function c_UMG_CharacterMotivePreviewShowCard:OnUnInitialize()
end

function c_UMG_CharacterMotivePreviewShowCard:OnShow()
  if not self.PreviewSystem then
    return
  end
  local motiveTableID = self.PreviewSystem:GetCurPreviewID()
  local playerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if playerDetailDataModule then
    local motiveItemID = playerDetailDataModule:GetItemIDByMotiveID(motiveTableID, true)
    local motiveData = self.PreviewSystem:GetMotiveData(motiveItemID)
    if not motiveData then
      return
    end
    local motiveArtworkPath = motiveData:GetMotiveArtworkPath()
    local motiveIconPath = motiveData:GetMotiveSurfacePath()
    if not motiveIconPath or not motiveArtworkPath then
      _SP.Logger.LogError("c_UMG_CharacterMotivePreviewShowCard:OnShow motiveIconPath or motiveArtworkPath is nil! Bug from C_MotiveTable")
      return
    end
    self.WidgetBP.Icon_MotiveCard:SetTexturesByPath(motiveArtworkPath, motiveArtworkPath, true)
  end
end

function c_UMG_CharacterMotivePreviewShowCard:OnHidden()
end

function c_UMG_CharacterMotivePreviewShowCard:BindEvent_UMG_Common_Top_OnlyClose_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ViewModel:CloseWidget(self.WidgetName)
end

return c_UMG_CharacterMotivePreviewShowCard
