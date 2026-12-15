local c_UMG_CharacterMotive_ShowCard = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterMotive_ShowCard:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
end

function c_UMG_CharacterMotive_ShowCard:OnUnInitialize()
end

function c_UMG_CharacterMotive_ShowCard:OnShow()
  local curMotiveUID = self.ParentSubModule:OnGetCurMotiveUID()
  local playerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if playerDetailDataModule then
    local motiveArtworkPath = playerDetailDataModule:GetMotiveArtworkPath(curMotiveUID)
    local motiveIconPath = playerDetailDataModule:GetMotiveSurfacePath(curMotiveUID)
    if not motiveIconPath or not motiveArtworkPath then
      _SP.Logger.LogError("c_UMG_CharacterMotive_ShowCard:OnShow motiveIconPath or motiveArtworkPath is nil! Bug from C_MotiveTable")
      return
    end
    self.WidgetBP.Icon_MotiveCard:SetTexturesByPath(motiveArtworkPath, motiveArtworkPath, true)
  end
end

function c_UMG_CharacterMotive_ShowCard:OnHidden()
end

function c_UMG_CharacterMotive_ShowCard:BindEvent_UMG_Common_Top_OnlyClose_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ViewModel:CloseWidget(self.WidgetName)
end

return c_UMG_CharacterMotive_ShowCard
