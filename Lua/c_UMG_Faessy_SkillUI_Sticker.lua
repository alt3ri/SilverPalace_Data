local c_UMG_Faessy_SkillUI_Sticker = _SP.MakeClass("Module/CommonSubModule/SubModule_NavigationTrack/Controller/c_UMG_NavigationTrack_Base")

function c_UMG_Faessy_SkillUI_Sticker:OnInitialize()
  self:RegisterTick()
  self.StickerStepValue = self.WidgetBP.StickerStepValue or {0, 0.5}
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogFormat("c_UMG_Faessy_SkillUI_Sticker:OnInitialize PlayerDetailDataModule nil")
  end
  self.InstID = self.InConsumerID
end

function c_UMG_Faessy_SkillUI_Sticker:OnUnInitialize()
  self:UnRegisterTick()
end

function c_UMG_Faessy_SkillUI_Sticker:OnTick(DeltaTime)
  self:RefreshDisplay()
end

function c_UMG_Faessy_SkillUI_Sticker:OnShow()
  self.WidgetBP:StopAllAnimations()
  local AnimTime = self.WidgetBP.Bg_Out:GetEndTime() - 0.01
  self.WidgetBP:PlayAnimation(self.WidgetBP.Bg_Out, AnimTime)
  self.bShowSticker = false
end

function c_UMG_Faessy_SkillUI_Sticker:OnHidden()
end

function c_UMG_Faessy_SkillUI_Sticker:RefreshDisplay()
  if not self.InstID then
    return
  end
  local CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  if not CharacterInfo then
    return
  end
  local UseSticker = CharacterInfo:IsCharacterSpecialTagEnabled(self.InstID, 1014001)
  if UseSticker and not self.bShowSticker then
    self.WidgetBP:StopAnimation(self.WidgetBP.Bg_Out)
    self.WidgetBP:PlayAnimation(self.WidgetBP.Bg_In)
    self:InitSpine(CharacterInfo)
    self.bShowSticker = true
  elseif not UseSticker and self.bShowSticker then
    self.WidgetBP:StopAnimation(self.WidgetBP.Bg_In)
    self.WidgetBP:PlayAnimation(self.WidgetBP.Bg_Out)
    self.bShowSticker = false
  end
end

function c_UMG_Faessy_SkillUI_Sticker:InitSpine(CharacterInfo)
  if not self.InstID then
    return
  end
  local bHasEnergy, EnergyCur, EnergyMax = CharacterInfo:GetWeaponDepotAllEnergyByInstID_CPP(self.InstID, 0, 101401)
  if not bHasEnergy then
    return
  end
  local percent = EnergyCur / EnergyMax
  self.WidgetBP.Spine_Faessy_Emoji_Fish:ClearTrack(0)
  self.WidgetBP.Spine_Faessy_Emoji_Workhard:ClearTrack(0)
  if percent > self.StickerStepValue[2] then
    self.WidgetBP.Spine_Faessy_Emoji_Fish:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Spine_Faessy_Emoji_Workhard:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Spine_Faessy_Emoji_Workhard:SetAnimation(0, "S1_In", false)
    self.WidgetBP.Spine_Faessy_Emoji_Workhard:AddAnimation(0, "S1_Loop", true, 0)
    _SP.AudioUtil.PlayAudioAt2DSync(250642)
  elseif percent >= self.StickerStepValue[1] then
    self.WidgetBP.Spine_Faessy_Emoji_Fish:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Spine_Faessy_Emoji_Workhard:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Spine_Faessy_Emoji_Fish:SetAnimation(0, "S1_In", false)
    self.WidgetBP.Spine_Faessy_Emoji_Fish:AddAnimation(0, "S1_Loop", true, 0)
    _SP.AudioUtil.PlayAudioAt2DSync(250640)
  end
end

return c_UMG_Faessy_SkillUI_Sticker
