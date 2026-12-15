local c_UMG_LetterUI_Content = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

local function GetRichTextTransData(LanguageID)
  if not LanguageID or "" == LanguageID or 0 == tonumber(LanguageID) then
    return ""
  end
  local Text = _SP.MultiLanguageManager:GetLanguageTransData(LanguageID)
  return _SP.RichTextUtil.TryRichTextConversation(Text)
end

function c_UMG_LetterUI_Content:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Title_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Receive_UMG_Letter_UI_Character_Head_Item_Img_Photo_Bg_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Receive_UMG_Letter_UI_Character_Head_Item_Img_Photo_Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Receive_UMG_Letter_UI_Character_Head_Item_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Receive_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Receive_Text_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Receive_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ReplyMail_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ReplyMail_Text_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ReplyMail_UMG_Letter_UI_Character_Head_Item_1_Img_Photo_Bg_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    ReplyMail_UMG_Letter_UI_Character_Head_Item_1_Img_Photo_Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ReplyMail_UMG_Letter_UI_Character_Head_Item_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ReplyMail_CP_RewardInputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ReplyMail_Button_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ReplyMail_UniFallView_Item_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ReplyMail_RetainerBox_Information_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ReplyMail_VerticalBox_Information_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ReplyMail_Tex_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ReplyMail_Tex_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ReplyMail_Text_Name1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ReplyMail_Text_Name1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ReplyMail_Nothing_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ReplyMail_TextBlock_NoItemTips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ReplyMail_UMG_LetterUI_Favorability_Item_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ReplyMail_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Reply_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Receive_UMG_TaskTab_Item_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Reply_Text_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Reply_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Reply_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Reply_1_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Reply_1_Text_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Reply_1_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Reply_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Ol_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_Text_Close_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.LetterUISystem = self:GetSubModuleSystem("LetterUI")
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.ReplyOptionList = {}
  self.ReadRequestLetterId = nil
  self.RenderVersion = 0
  self.bCanClose = true
  self.bReplyConfigValid = false
  self.bIsShown = false
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.RefreshCloseControls)
  if self.LetterUISystem then
    self.OnDataChangedBindId = self.LetterUISystem:RegisterOnDataChanged(self, self.OnDataChanged)
  end
end

function c_UMG_LetterUI_Content:OnUnInitialize()
  self.bIsShown = false
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  if self.LetterUISystem and self.OnDataChangedBindId then
    self.LetterUISystem:UnRegisterOnDataChanged(self.OnDataChangedBindId)
  end
  self.OnDataChangedBindId = nil
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self.ReplyOptionList = {}
  self.LetterUISystem = nil
end

function c_UMG_LetterUI_Content:OnShow()
  self.bIsShown = true
  self:RefreshCurrentLetter()
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_Text_Close_Text", 1910000034)
  self:RefreshCloseControls()
end

function c_UMG_LetterUI_Content:OnControllerFadeInAnimationEnd()
  c_UMG_LetterUI_Content.Super.OnControllerFadeInAnimationEnd(self)
  self:RefreshCloseControls()
end

function c_UMG_LetterUI_Content:OnHidden()
  self.bIsShown = false
  self.RenderVersion = self.RenderVersion + 1
  self.ReadRequestLetterId = nil
  self.bCanClose = true
  self:ResetPresentation()
  self:RefreshCloseControls()
end

function c_UMG_LetterUI_Content:GetLetterModule()
  return self.LetterUISystem and self.LetterUISystem.LetterModule or nil
end

function c_UMG_LetterUI_Content:GetSenderText(UIInfo, NameField)
  return GetRichTextTransData(UIInfo and UIInfo[NameField] or nil)
end

function c_UMG_LetterUI_Content:IsLetterReplied(Data)
  if not Data then
    return false
  end
  local EnmLetterState = _SP.MsgEnum.EnmLetterState
  return Data.State == EnmLetterState.ENM_LETTER_STATE_REPLIED or (Data.RepliedOptionId or 0) > 0
end

function c_UMG_LetterUI_Content:ResetPresentation()
  local Hide = UE.ESlateVisibility.Collapsed
  self.ReplyOptionList = {}
  self.bReplyConfigValid = false
  self.WidgetBinding.Title_Text_Title_Text = ""
  self.WidgetBinding.Receive_Text_Title_Text = ""
  self.WidgetBinding.Receive_Text_Content_Text = ""
  self.WidgetBinding.Receive_Text_Name_Text = ""
  self.WidgetBinding.Receive_UMG_Letter_UI_Character_Head_Item_Visibility = Hide
  self.WidgetBinding.Receive_UMG_Letter_UI_Character_Head_Item_Img_Photo_Bg_Visibility = Hide
  self.WidgetBinding.Btn_Reply_Visibility = Hide
  self.WidgetBinding.Btn_Reply_1_Visibility = Hide
  self.WidgetBinding.Btn_Reply_Text_Content_Text = ""
  self.WidgetBinding.Btn_Reply_1_Text_Content_Text = ""
  self.WidgetBinding.ReplyMail_Visibility = Hide
  self.WidgetBinding.ReplyMail_Text_Title_Text = ""
  self.WidgetBinding.ReplyMail_Text_Name1_Text = ""
  self.WidgetBinding.ReplyMail_Tex_Content_Text = ""
  self.WidgetBinding.ReplyMail_UMG_Letter_UI_Character_Head_Item_1_Visibility = Hide
  self.WidgetBinding.ReplyMail_UMG_Letter_UI_Character_Head_Item_1_Img_Photo_Bg_Visibility = Hide
  self.WidgetBinding.ReplyMail_CP_RewardInputPrompt_Visibility = Hide
  self.WidgetBinding.ReplyMail_Button_InputPrompt_Visibility = Hide
  self.WidgetBinding.ReplyMail_UniFallView_Item_Visibility = Hide
  self.WidgetBinding.ReplyMail_RetainerBox_Information_Visibility = Hide
  self.WidgetBinding.ReplyMail_VerticalBox_Information_Visibility = Hide
  self.WidgetBinding.ReplyMail_Nothing_Visibility = Hide
  self.WidgetBinding.ReplyMail_TextBlock_NoItemTips_Visibility = Hide
  self.WidgetBinding.ReplyMail_UMG_LetterUI_Favorability_Item_Visibility = Hide
  self.WidgetBinding.Receive_UMG_TaskTab_Item_Visibility = Hide
  self.WidgetBinding.Ol_Btn_Visibility = Hide
end

function c_UMG_LetterUI_Content:RenderReceivedLetter(LetterId, UIInfo)
  local Show = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.Title_Text_Title_Text = GetRichTextTransData(UIInfo.Title)
  self.WidgetBinding.Receive_Text_Title_Text = self:GetSenderText(UIInfo, "ReceiverName")
  self.WidgetBinding.Receive_Text_Name_Text = self:GetSenderText(UIInfo, "SenderName")
  self.WidgetBinding.Receive_Text_Content_Text = GetRichTextTransData(UIInfo.Content)
  self.WidgetBinding.Receive_UMG_Letter_UI_Character_Head_Item_Visibility = Show
  if UIInfo.SenderIcon and UIInfo.SenderIcon ~= "" then
    self.IconLoader:LoadIcon(UIInfo.SenderIcon, self, self.OnSenderIconLoaded, LetterId, self.RenderVersion)
  end
end

function c_UMG_LetterUI_Content:OnSenderIconLoaded(Texture, LetterId, RenderVersion)
  if not (Texture and self.bIsShown and self.LetterUISystem) or self.LetterUISystem.CurrentLetterId ~= LetterId or self.RenderVersion ~= RenderVersion then
    return
  end
  self.WidgetBinding.Receive_UMG_Letter_UI_Character_Head_Item_Img_Photo_Bg_SetBrushFromTexture = Texture
  self.WidgetBinding.Receive_UMG_Letter_UI_Character_Head_Item_Img_Photo_Bg_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
end

function c_UMG_LetterUI_Content:GetValidatedTextReplyOptions(LetterId)
  local LetterModule = self:GetLetterModule()
  local SourceList = LetterModule and LetterModule:GetLetterReplyOptionListByLetterId(LetterId) or nil
  if type(SourceList) ~= "table" or #SourceList < 1 or #SourceList > 2 then
    _SP.Logger.LogError("c_UMG_LetterUI_Content:GetValidatedTextReplyOptions expects 1-2 options. LetterId:%s Count:%s", tostring(LetterId), tostring(type(SourceList) == "table" and #SourceList or 0))
    return nil
  end
  local LetterOptionType = _SP.DataManager.DataEnumTypeConfig.LetterOptionType
  local ResultList = {}
  for Index = 1, #SourceList do
    local OptionData = SourceList[Index]
    local ReplyOptionId = OptionData and tonumber(OptionData.ReplyOptionId) or nil
    if not ReplyOptionId or ReplyOptionId <= 0 or OptionData.ReplyOptionType ~= LetterOptionType.Text then
      _SP.Logger.LogError("c_UMG_LetterUI_Content:GetValidatedTextReplyOptions invalid text option. LetterId:%s Index:%s OptionId:%s OptionType:%s", tostring(LetterId), tostring(Index), tostring(OptionData and OptionData.ReplyOptionId), tostring(OptionData and OptionData.ReplyOptionType))
      return nil
    end
    ResultList[#ResultList + 1] = OptionData
  end
  table.sort(ResultList, function(Left, Right)
    return tonumber(Left.ReplyOptionId) < tonumber(Right.ReplyOptionId)
  end)
  return ResultList
end

function c_UMG_LetterUI_Content:RenderReplyOptions(OptionList)
  local Show = UE.ESlateVisibility.SelfHitTestInvisible
  local Hide = UE.ESlateVisibility.Collapsed
  self.ReplyOptionList = OptionList
  self.bReplyConfigValid = true
  self.WidgetBinding.Ol_Btn_Visibility = Show
  self.WidgetBinding.Btn_Reply_Visibility = Show
  self.WidgetBinding.Btn_Reply_bDisable = false
  self.WidgetBinding.Btn_Reply_Btn_ClickArea_bIsEnabled = true
  self.WidgetBinding.Btn_Reply_Text_Content_Text = GetRichTextTransData(OptionList[1].Title)
  local SecondOption = OptionList[2]
  self.WidgetBinding.Btn_Reply_1_Visibility = SecondOption and Show or Hide
  self.WidgetBinding.Btn_Reply_1_bDisable = false
  self.WidgetBinding.Btn_Reply_1_Btn_ClickArea_bIsEnabled = nil ~= SecondOption
  self.WidgetBinding.Btn_Reply_1_Text_Content_Text = SecondOption and GetRichTextTransData(SecondOption.Title) or ""
end

function c_UMG_LetterUI_Content:RenderRepliedContent(LetterId, Data, UIInfo)
  local ReplyOptionId = tonumber(Data.RepliedOptionId)
  local LetterModule = self:GetLetterModule()
  local OptionData = ReplyOptionId and ReplyOptionId > 0 and LetterModule and LetterModule:GetLetterReplyOptionDataByOptionId(ReplyOptionId) or nil
  if not OptionData then
    _SP.Logger.LogError("c_UMG_LetterUI_Content:RenderRepliedContent reply option missing. LetterId:%s RepliedOptionId:%s", tostring(LetterId), tostring(Data.RepliedOptionId))
    return
  end
  local Show = UE.ESlateVisibility.SelfHitTestInvisible
  local Hide = UE.ESlateVisibility.Collapsed
  local ReplyReceiver = self:GetSenderText(UIInfo, "ReplyRecieverName")
  if "" == ReplyReceiver then
    ReplyReceiver = self:GetSenderText(UIInfo, "SenderName")
  end
  self.WidgetBinding.ReplyMail_Visibility = Show
  self.WidgetBinding.ReplyMail_Text_Title_Visibility = Show
  self.WidgetBinding.ReplyMail_Text_Title_Text = ReplyReceiver
  self.WidgetBinding.ReplyMail_Text_Name1_Visibility = Show
  self.WidgetBinding.ReplyMail_Text_Name1_Text = self.LetterUISystem:GetPlayerName()
  self.WidgetBinding.ReplyMail_Tex_Content_Visibility = Show
  self.WidgetBinding.ReplyMail_Tex_Content_Text = GetRichTextTransData(OptionData.Content)
  self.WidgetBinding.ReplyMail_RetainerBox_Information_Visibility = Show
  self.WidgetBinding.ReplyMail_VerticalBox_Information_Visibility = Show
  self.WidgetBinding.ReplyMail_UMG_Letter_UI_Character_Head_Item_1_Visibility = Show
  self.WidgetBinding.ReplyMail_UniFallView_Item_Visibility = Hide
  self.WidgetBinding.ReplyMail_UMG_LetterUI_Favorability_Item_Visibility = Hide
  self.WidgetBinding.ReplyMail_CP_RewardInputPrompt_Visibility = Hide
  self.WidgetBinding.ReplyMail_Button_InputPrompt_Visibility = Hide
  self.WidgetBinding.ReplyMail_Nothing_Visibility = Hide
  self.WidgetBinding.ReplyMail_TextBlock_NoItemTips_Visibility = Hide
  local PlayerHeadTexture = self.LetterUISystem:GetPlayerHeadTexture()
  if PlayerHeadTexture then
    self.WidgetBinding.ReplyMail_UMG_Letter_UI_Character_Head_Item_1_Img_Photo_Bg_SetBrushFromTexture = PlayerHeadTexture
    self.WidgetBinding.ReplyMail_UMG_Letter_UI_Character_Head_Item_1_Img_Photo_Bg_Visibility = Show
  end
end

function c_UMG_LetterUI_Content:RefreshCurrentLetter()
  self.RenderVersion = self.RenderVersion + 1
  self.bCanClose = true
  self:ResetPresentation()
  local LetterId = self.LetterUISystem and self.LetterUISystem.CurrentLetterId or nil
  local LetterModule = self:GetLetterModule()
  local Data = LetterId and LetterModule and LetterModule:GetLetterDataByLetterId(LetterId) or nil
  local UIInfo = LetterId and LetterModule and LetterModule:GetLetterUIInfoByLetterId(LetterId) or nil
  if not (LetterId and Data) or not UIInfo then
    _SP.Logger.LogError("c_UMG_LetterUI_Content:RefreshCurrentLetter missing context. LetterId:%s Data:%s UIInfo:%s", tostring(LetterId), tostring(nil ~= Data), tostring(nil ~= UIInfo))
    return
  end
  self:RenderReceivedLetter(LetterId, UIInfo)
  local EnmLetterState = _SP.MsgEnum.EnmLetterState
  if Data.State == EnmLetterState.ENM_LETTER_STATE_UNREAD then
    if self.ReadRequestLetterId ~= LetterId then
      self.ReadRequestLetterId = LetterId
      LetterModule:RequestLetterRead(LetterId)
    end
  else
    self.ReadRequestLetterId = nil
  end
  if true ~= Data.bNeedReply then
    return
  end
  if self:IsLetterReplied(Data) then
    self:RenderRepliedContent(LetterId, Data, UIInfo)
    return true
  end
  local OptionList = self:GetValidatedTextReplyOptions(LetterId)
  if not OptionList then
    return
  end
  self.bCanClose = false
  self:RenderReplyOptions(OptionList)
end

function c_UMG_LetterUI_Content:OnDataChanged()
  if self.bIsShown then
    local bWasWaitingForReply = not self.bCanClose
    local bIsReplied = self:RefreshCurrentLetter()
    self:RefreshCloseControls()
    if bWasWaitingForReply and bIsReplied then
      local ScrollBox = self.WidgetBP.UMG_Common_ScrollBox_Ver.SPScrollBox
      ScrollBox:EndInertialScrolling()
      ScrollBox:ScrollToEnd()
    end
  end
end

function c_UMG_LetterUI_Content:RefreshCloseControls()
  local bShow = self.bIsShown and self:CanCloseCurrentLetter() and _SP.GameSettingSystem:GetCurrentInputDevice() ~= UE.EHardwareDevicePrimaryType.Gamepad
  local Visibility = UE.ESlateVisibility
  self.WidgetBinding.Btn_Close_Visibility = bShow and Visibility.Visible or Visibility.Collapsed
  self.WidgetBP.UMG_Common_ClosePrompt:SetVisibility(bShow and Visibility.SelfHitTestInvisible or Visibility.Collapsed)
end

function c_UMG_LetterUI_Content:CanCloseCurrentLetter()
  if not self.bOnControllerFadeInAnimationEndCalled then
    return false
  end
  local LetterId = self.LetterUISystem and self.LetterUISystem.CurrentLetterId or nil
  local LetterModule = self:GetLetterModule()
  local Data = LetterId and LetterModule and LetterModule:GetLetterDataByLetterId(LetterId) or nil
  if not Data or Data.bNeedReply ~= true or self:IsLetterReplied(Data) then
    return true
  end
  return true ~= self.bReplyConfigValid or true == self.bCanClose
end

function c_UMG_LetterUI_Content:TryClose()
  if not self:CanCloseCurrentLetter() then
    return false
  end
  if self.LetterUISystem then
    self.LetterUISystem:TryExitSystem()
  end
  return true
end

function c_UMG_LetterUI_Content:SubmitReplyOption(OptionIndex)
  local OptionData = self.ReplyOptionList[OptionIndex]
  local LetterId = self.LetterUISystem and self.LetterUISystem.CurrentLetterId or nil
  local LetterModule = self:GetLetterModule()
  local Data = LetterId and LetterModule and LetterModule:GetLetterDataByLetterId(LetterId) or nil
  if not (OptionData and LetterId and Data) or Data.bNeedReply ~= true or self:IsLetterReplied(Data) then
    return
  end
  local LetterOptionType = _SP.DataManager.DataEnumTypeConfig.LetterOptionType
  if OptionData.ReplyOptionType ~= LetterOptionType.Text then
    return
  end
  LetterModule:RequestLetterReply(LetterId, OptionData.ReplyOptionId, {})
  _SP.UIManager:SwitchFocus(self.WidgetBP.Cp_Envelope)
end

function c_UMG_LetterUI_Content:BindEvent_Btn_Reply_Btn_ClickArea_OnClicked()
  self:SubmitReplyOption(1)
end

function c_UMG_LetterUI_Content:BindEvent_Btn_Reply_1_Btn_ClickArea_OnClicked()
  self:SubmitReplyOption(2)
end

function c_UMG_LetterUI_Content:BindEvent_Btn_Close_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self:TryClose()
end

function c_UMG_LetterUI_Content:BindEvent_Btn_CloseArea_OnClicked()
  self:TryClose()
end

function c_UMG_LetterUI_Content:OnExitKeyExecute()
  self:TryClose()
  return true
end

return c_UMG_LetterUI_Content
