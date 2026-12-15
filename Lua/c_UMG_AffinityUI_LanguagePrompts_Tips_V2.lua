local c_UMG_AffinityUI_LanguagePrompts_Tips_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AffinityUI_LanguagePrompts_Tips_V2:OnConstruct(ViewModel, ParentController, WidgetBP)
  self.ViewModel = ViewModel
  self.ParentController = ParentController
  self.WidgetBP = WidgetBP
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Dialogue_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Dialogue_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Dialogue_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Dialogue_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Dialogue_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Dialogue_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Dialogue_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  self.GeneratedVMBindInfo_ReadOnly = {
    SPTextBlock_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.AffinityMainUI = self.ParentController:GetSubModuleSystem("AffinityMainUI")
  if self.OnSelectPlayItemDeleID then
    self.AffinityMainUI:UnRegisterOnSelectPlayItem(self.OnSelectPlayItemDeleID)
    self.OnSelectPlayItemDeleID = nil
  end
  self.OnSelectPlayItemDeleID = self.AffinityMainUI:RegisterOnSelectPlayItem(self, self.RefreshVoiceData)
  self:ResetVoiceData()
  self:RefreshVoiceData()
end

function c_UMG_AffinityUI_LanguagePrompts_Tips_V2:ResetVoiceData()
  self.VoiceID = nil
  self.Content = nil
  self.bUnlock = false
  self.PlayAudioID = nil
  self.PrevItemIndex = -1
  self.CurrItemIndex = -1
end

function c_UMG_AffinityUI_LanguagePrompts_Tips_V2:RefreshVoiceData()
  local PrevItemIndex, CurrItemIndex = self.AffinityMainUI:GetSelectedPlayItemIndex()
  local CurrentAffinityCharacterDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  if not CurrentAffinityCharacterDetailData then
    return
  end
  local VoiceData = CurrentAffinityCharacterDetailData.Voices and CurrentAffinityCharacterDetailData.Voices[CurrItemIndex]
  self:ResetVoiceData()
  if VoiceData then
    self.PrevItemIndex = PrevItemIndex
    self.CurrItemIndex = CurrItemIndex
    self.bUnlock = VoiceData.IsUnlocked
    self.Content = VoiceData.Content
    self.VoiceID = VoiceData.VoiceID
    self.PlayAudioID = VoiceData.PlayAudioID
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Text_Dialogue:SetText(_SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(self.Content)))
  else
    if self.PlayAudioID then
      self:OnAudioEnd(-1, self.PlayAudioID)
    else
      self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    return
  end
  if self.PlayAudioID then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Common_In)
  end
end

function c_UMG_AffinityUI_LanguagePrompts_Tips_V2:OnAudioEnd(PlayingID, PlayAudioID)
  _SP.Logger.Log("c_UMG_AffinityUI_LanguagePrompts_Tips_V2:OnAudioEnd PlayingID: " .. tostring(PlayingID) .. "PlayAudioID: " .. tostring(PlayAudioID) .. " self.PlayAudioID: " .. tostring(self.PlayAudioID))
  if self.PlayAudioID == PlayAudioID then
    if not self.AffinityMainUI.OnSelectedPlayItemEnd then
      return
    end
    self.AffinityMainUI.OnSelectedPlayItemEnd:Broadcast(self.CurrItemIndex)
    self.AffinityMainUI:SetSelectedPlayItemIndex(-1)
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_AffinityUI_LanguagePrompts_Tips_V2:OnDestruct()
  if self.OnSelectPlayItemDeleID then
    self.AffinityMainUI:UnRegisterOnSelectPlayItem(self.OnSelectPlayItemDeleID)
    self.OnSelectPlayItemDeleID = nil
  end
end

return c_UMG_AffinityUI_LanguagePrompts_Tips_V2
