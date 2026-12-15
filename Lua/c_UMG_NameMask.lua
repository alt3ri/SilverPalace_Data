local c_UMG_NameMask = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_NameMask:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.SM_NameMask = _SP.ModuleManager:GetSubModule("TextMask")
  if not self.SM_NameMask then
    _SP.Logger.LogError("c_UMG_NameMask:OnInitialize self.SM_NameMask is nil pls check")
    return
  end
  self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_WBPText", 1000001008)
  self._BindIDTextMaskRevealResult = self.SM_NameMask:RegisterTextMaskRevealResult(self, self.OnTextMaskRevealResult)
  self._BindIDTextMaskStateChanged = self.SM_NameMask:RegisterTextMaskStateChanged(self, self.OnTextMaskStateChanged)
end

function c_UMG_NameMask:OnUnInitialize()
  if self.SM_NameMask then
    if self._BindIDTextMaskRevealedIDListQueryResult then
      self.SM_NameMask:UnRegisterTextMaskRevealedIDListQueryResult(self._BindIDTextMaskRevealedIDListQueryResult)
    end
    if self._BindIDTextMaskRevealResult then
      self.SM_NameMask:UnRegisterTextMaskRevealResult(self._BindIDTextMaskRevealResult)
    end
    if self._BindIDTextMaskStateChanged then
      self.SM_NameMask:UnRegisterTextMaskStateChanged(self._BindIDTextMaskStateChanged)
    end
  end
  self._BindIDTextMaskRevealedIDListQueryResult = nil
  self._BindIDTextMaskRevealResult = nil
  self._BindIDTextMaskStateChanged = nil
end

function c_UMG_NameMask:OnShow()
  self.bCanceled = false
  self.FadeAnimPlaying = false
  if self.WidgetBP and self.WidgetBP.Btn_Click then
    self.WidgetBP.Btn_Click:SetVisibility(UE.ESlateVisibility.Visible)
  end
  if self.WidgetBP and self.WidgetBP.Img_Btn then
    self.WidgetBP.Img_Btn:SetVisibility(UE.ESlateVisibility.Visible)
  end
  if self.NameMaskInfo then
    self:_EvaluateNameMaskState()
  end
end

function c_UMG_NameMask:OnHidden()
  self.bCanceled = true
end

function c_UMG_NameMask:GetUnlockContent()
  local global_event_module = self:GetOtherSubModule("GlobalEvent")
  local unlock_desc, unlock_params
  if nil ~= global_event_module then
    unlock_desc, unlock_params = global_event_module:GetUnlockConditionUnFinishDesc(self.LockContentID, true)
  end
  return unlock_desc, unlock_params
end

function c_UMG_NameMask:_SetNameMaskText()
  if not self.NameMaskInfo or not self.NameMaskInfo.USPRichTextBlock then
    return
  end
  if self.bHasTextMaskTag then
    self.NameMaskInfo.USPRichTextBlock:SetText(_SP.UIUtil.GetLocalizedTextMaskTextByID(self.NameMaskInfo.NameMaskTransID))
  else
    self.NameMaskInfo.USPRichTextBlock:SetText(_SP.MultiLanguageManager:GetLanguageTransData(self.NameMaskInfo.NameMaskTransID))
  end
end

function c_UMG_NameMask:_ShowMaskWaitingForQuery()
  if not self.NameMaskInfo or self.bCanceled then
    return
  end
  self:_SetNameMaskText()
  self:_ControlShowNameMask(true)
end

function c_UMG_NameMask:_EvaluateNameMaskState()
  if not self.NameMaskInfo or self.FadeAnimPlaying or self.bCanceled then
    return
  end
  self:_SetNameMaskText()
  if not self.bHasTextMaskTag then
    self:_ControlShowNameMask(false)
    return
  end
  local MaskID = self.NameMaskInfo.MaskID
  if not MaskID or not self.SM_NameMask then
    _SP.Logger.LogError("c_UMG_NameMask:_EvaluateNameMaskState MaskID or SM_NameMask is nil")
    self:_ControlShowNameMask(true)
    return
  end
  local bConditionReached = self.SM_NameMask:IsTextMaskUnlockConditionReached(MaskID) == true
  local bPlayerRevealed = true == self._ConfirmedRevealForCurrentMask
  if self._ConfirmedRevealForCurrentMask == nil and self.bTextMaskRevealedIDListSynced then
    bPlayerRevealed = true == self.SM_NameMask:IsTextMaskPlayerRevealed(MaskID)
  end
  if bPlayerRevealed then
    self:_ControlShowNameMask(false)
    return
  end
  if not bConditionReached or not self.bTextMaskRevealedIDListSynced then
    self:_ControlShowNameMask(true)
    return
  end
  self:OnConfirmed()
end

function c_UMG_NameMask:OnTextMaskRevealedIDListQueryResult(bSuccess, Result)
  if nil == bSuccess and nil == Result then
    self.bTextMaskRevealedIDListSynced = false
    self._ConfirmedRevealForCurrentMask = nil
    if not self.FadeAnimPlaying then
      self:_ShowMaskWaitingForQuery()
    end
    return
  end
  if true == bSuccess then
    self.bTextMaskRevealedIDListSynced = true
    if self.NameMaskInfo and self.NameMaskInfo.MaskID then
      self._ConfirmedRevealForCurrentMask = true == self.SM_NameMask:IsTextMaskPlayerRevealed(self.NameMaskInfo.MaskID)
      if self._ConfirmedRevealForCurrentMask then
        self._RevealRequestFailedForCurrentMask = false
      end
    end
    self:_EvaluateNameMaskState()
    return
  end
  if not self.bTextMaskRevealedIDListSynced and not self.FadeAnimPlaying then
    self:_ShowMaskWaitingForQuery()
  end
end

function c_UMG_NameMask:OnTextMaskStateChanged(MaskID, bRevealed)
  if not self.NameMaskInfo or not self.SM_NameMask then
    return
  end
  local CurrentMaskID = self.NameMaskInfo.MaskID
  if nil == CurrentMaskID then
    return
  end
  local NumericMaskID = tonumber(MaskID)
  local bCurrentMaskGroupChanged = NumericMaskID == tonumber(CurrentMaskID)
  if not bCurrentMaskGroupChanged and self.bTextMaskRevealedIDListSynced then
    local bCurrentMaskRevealed = self.SM_NameMask:IsTextMaskPlayerRevealed(CurrentMaskID) == true
    if bCurrentMaskRevealed ~= (true == self._ConfirmedRevealForCurrentMask) then
      bCurrentMaskGroupChanged = true
    end
  end
  if not bCurrentMaskGroupChanged then
    return
  end
  local bCurrentMaskRevealed = self.SM_NameMask:IsTextMaskPlayerRevealed(CurrentMaskID) == true
  self._ConfirmedRevealForCurrentMask = bCurrentMaskRevealed
  if bCurrentMaskRevealed then
    self._RevealRequestFailedForCurrentMask = false
  end
  if self.FadeAnimPlaying or self.bCanceled then
    return
  end
  if bCurrentMaskRevealed then
    self:_SetNameMaskText()
    self:_ControlShowNameMask(false)
  elseif self.bTextMaskRevealedIDListSynced then
    self:_EvaluateNameMaskState()
  else
    self:_ShowMaskWaitingForQuery()
  end
end

function c_UMG_NameMask:OnTextMaskRevealResult(MaskID, Result)
  if tonumber(MaskID) ~= tonumber(self.NameMaskInfo and self.NameMaskInfo.MaskID) then
    return
  end
  if 0 == Result then
    self._RevealRequestFailedForCurrentMask = false
    return
  end
  self._RevealRequestFailedForCurrentMask = true
  _SP.Logger.LogWarn("c_UMG_NameMask:OnTextMaskRevealResult failed MaskID=%s result=%s", tostring(MaskID), tostring(Result))
  if not self.FadeAnimPlaying and not self.bCanceled and self.SM_NameMask and not self.SM_NameMask:IsTextMaskUnlockConditionReached(MaskID) then
    self:_SetNameMaskText()
    self:_ControlShowNameMask(true)
  end
end

function c_UMG_NameMask:BindEvent_Btn_Click_OnClicked()
  if self.FadeAnimPlaying then
    return
  end
  local unlock_condition = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_UnlockConditionTable, self.LockContentID)
  if not unlock_condition or not unlock_condition.UnFinishDesc then
    _SP.Logger.LogError("c_UMG_NameMask:BindEvent_Btn_Click_OnClicked unlock_condition or unlock_condition.UnFinishDesc is nil pls check ID:%s", tostring(self.LockContentID))
    return
  end
  local unlock_desc, unlock_params = self:GetUnlockContent()
  local LockContentTransID = unlock_condition.UnFinishDesc
  local ConfirmWindowParams = {
    Obj = self,
    CallBack = self.OnConfirmed,
    LockContentTransID = LockContentTransID,
    UnlockDesc = unlock_desc,
    UnlockParams = unlock_params
  }
  _SP.SystemFunctionController:SwitchFloatingGroup("CharacterNameReveal", "CharacterNameReveal", ConfirmWindowParams, false)
end

function c_UMG_NameMask:OnConfirmed()
  if self.FadeAnimPlaying or self.bCanceled then
    return
  end
  self.FadeAnimPlaying = true
  local MaskID = self.NameMaskInfo and self.NameMaskInfo.MaskID
  self._CurrentRevealAnimationMaskID = MaskID
  self._RevealRequestFailedForCurrentMask = false
  local AnimParams = {
    WidgetBP = self.WidgetBP,
    LuaObject = self,
    Callback = self.OnFadeAnimPlayFinished,
    AnimationName = "Unlock",
    AnimationParams = {RestoreState = false}
  }
  if self.NameMaskInfo.ConfirmUnlockLuaObj and self.NameMaskInfo.ConfirmUnlockCallback then
    self.NameMaskInfo.ConfirmUnlockCallback(self.NameMaskInfo.ConfirmUnlockLuaObj)
  end
  if MaskID and self.SM_NameMask then
    if not self.SM_NameMask:ReqTextMaskReveal({MaskID}) then
      self._RevealRequestFailedForCurrentMask = true
    end
  else
    _SP.Logger.LogError("c_UMG_NameMask:OnConfirmed MaskID or SM_NameMask is nil")
  end
  if self.NameMaskInfo and self.NameMaskInfo.USPRichTextBlock and MaskID and self.SM_NameMask then
    local RevealedTransID = self.SM_NameMask:GetTextMaskRevealedTransID(MaskID)
    if nil ~= RevealedTransID then
      self.NameMaskInfo.USPRichTextBlock:SetText(_SP.UIUtil.GetLocalizedTextMaskTextByID(RevealedTransID))
    else
      _SP.Logger.LogError("c_UMG_NameMask:OnConfirmed revealed TransID is nil")
    end
  end
  self:PlayUserWidgetAnimation(AnimParams)
  self:_ControlShowNameMask(true, true)
end

function c_UMG_NameMask:OnFadeAnimPlayFinished()
  if self.bCanceled then
    return
  end
  local FinishedMaskID = self._CurrentRevealAnimationMaskID
  self.FadeAnimPlaying = false
  self._CurrentRevealAnimationMaskID = nil
  if self.NameMaskInfo and tonumber(self.NameMaskInfo.MaskID) ~= tonumber(FinishedMaskID) then
    self:_EvaluateNameMaskState()
    return
  end
  if self._RevealRequestFailedForCurrentMask and self.SM_NameMask and FinishedMaskID and not self.SM_NameMask:IsTextMaskUnlockConditionReached(FinishedMaskID) then
    self:_SetNameMaskText()
    self:_ControlShowNameMask(true)
    return
  end
  self:_SetNameMaskText()
  self:_ControlShowNameMask(false)
end

function c_UMG_NameMask:SetNameMaskInfo(NameMaskInfo)
  if self._BindIDTextMaskRevealedIDListQueryResult and self.SM_NameMask then
    self.SM_NameMask:UnRegisterTextMaskRevealedIDListQueryResult(self._BindIDTextMaskRevealedIDListQueryResult)
    self._BindIDTextMaskRevealedIDListQueryResult = nil
  end
  self.NameMaskInfo = NameMaskInfo
  local NameMaskTransID = NameMaskInfo.NameMaskTransID
  local bHasTextMaskTag, _, UnlockConditionTableKey, MaskID = _SP.UIUtil.GetDynamicNameMaskUnlocked(NameMaskTransID)
  self.NameMaskInfo.MaskID = MaskID
  self.bHasTextMaskTag = true == bHasTextMaskTag
  self.LockContentID = UnlockConditionTableKey
  self.bTextMaskRevealedIDListSynced = false
  self._ConfirmedRevealForCurrentMask = nil
  self._RevealRequestFailedForCurrentMask = false
  self:_EvaluateNameMaskState()
  if self.bHasTextMaskTag and MaskID and self.SM_NameMask then
    self._BindIDTextMaskRevealedIDListQueryResult = self.SM_NameMask:RegisterTextMaskRevealedIDListQueryResult(self, self.OnTextMaskRevealedIDListQueryResult)
  end
end

function c_UMG_NameMask:_ControlShowNameMask(bShow, bTextShow)
  if self.NameMaskInfo and self.NameMaskInfo.USPRichTextBlock then
    if nil == bTextShow then
      bTextShow = not bShow
    end
    self.NameMaskInfo.USPRichTextBlock:SetVisibility(bTextShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Hidden)
  end
  self.WidgetBP:SetVisibility(bShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

return c_UMG_NameMask
