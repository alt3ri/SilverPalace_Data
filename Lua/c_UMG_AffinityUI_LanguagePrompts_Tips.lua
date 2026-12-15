local c_UMG_AffinityUI_LanguagePrompts_Tips = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AffinityUI_LanguagePrompts_Tips:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SPTextBlock_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.AffinityMainUI = self:GetSubModuleSystem("AffinityMainUI")
  self:ResetVoiceData()
end

function c_UMG_AffinityUI_LanguagePrompts_Tips:OnUnInitialize()
end

function c_UMG_AffinityUI_LanguagePrompts_Tips:OnShow()
  self.OnSelectPlayItemDeleID = self.AffinityMainUI:RegisterOnSelectPlayItem(self, self.RefreshVoiceData)
end

function c_UMG_AffinityUI_LanguagePrompts_Tips:OnHidden()
  if self.OnSelectPlayItemDeleID then
    self.AffinityMainUI:UnRegisterOnSelectPlayItem(self.OnSelectPlayItemDeleID)
    self.OnSelectPlayItemDeleID = nil
  end
  if self.OnAudioEndDeleID then
    _SP.UIManager.UIAudioEndEventCenter:StopListenAudioEndEvent(self.OnAudioEndDeleID)
    self.OnAudioEndDeleID = nil
  end
end

function c_UMG_AffinityUI_LanguagePrompts_Tips:ResetVoiceData()
  self.VoiceID = nil
  self.Content = nil
  self.bUnlock = false
  self.PlayAudioID = nil
  self.PrevItemIndex = -1
  self.CurrItemIndex = -1
end

function c_UMG_AffinityUI_LanguagePrompts_Tips:RefreshVoiceData()
  local PrevItemIndex, CurrItemIndex = self.AffinityMainUI:GetSelectedPlayItemIndex()
  local CurrentAffinityCharacterDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  local VoiceData = CurrentAffinityCharacterDetailData.Voices[CurrItemIndex]
  if VoiceData then
    self.PrevItemIndex = PrevItemIndex
    self.CurrItemIndex = CurrItemIndex
    self.bUnlock = VoiceData.IsUnlocked
    self.Content = VoiceData.Content
    self.VoiceID = VoiceData.VoiceID
    self.PlayAudioID = VoiceData.PlayAudioID
    self:SetWidgetLuaBindingLocalizedText("SPTextBlock_Tips_Text", self.Content)
  else
    if self.PlayAudioID then
      self:OnAudioEnd(self.PlayAudioID)
    else
      self.ViewModel:CloseWidget(self.WidgetName)
    end
    return
  end
  if self.PlayAudioID then
    if self.OnAudioEndDeleID then
      _SP.UIManager.UIAudioEndEventCenter:StopListenAudioEndEvent(self.OnAudioEndDeleID)
      self.WidgetBP:PlayAnimation(self.WidgetBP.Common_In)
      self.OnAudioEndDeleID = nil
    end
    self.OnAudioEndDeleID = _SP.UIManager.UIAudioEndEventCenter:StartListenAudioEndEvent(self.PlayAudioID, 6, self, self.OnAudioEnd, self.PlayAudioID)
  end
end

function c_UMG_AffinityUI_LanguagePrompts_Tips:OnAudioEnd(PlayAudioID)
  if self.PlayAudioID == PlayAudioID then
    self.AffinityMainUI.OnSelectedPlayItemEnd:Broadcast(self.CurrItemIndex)
    self.ViewModel:CloseWidget(self.WidgetName)
  end
end

return c_UMG_AffinityUI_LanguagePrompts_Tips
