local c_UMG_Team_Rename_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Team_Rename_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TeamRename_Des = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamRename_Hint = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamRename_Num = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamRename_Tips = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamRename_TipsVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TeamRename_OK = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Btn_Btn_1_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamRename_Cancel = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Btn_Btn_2_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamRename_Title = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.TeamUISystem = self.ParentSubModule.SubSystems.TeamUISystem
  self.TeamID = nil
  self.TeamName = ""
  self.TeamMaxNum = self.ParentSubModule.SubModuleConfig.TeamMaxNum
  self.LimitInputNum = self.ParentSubModule.SubModuleConfig.LimitInputNum
end

function c_UMG_Team_Rename_V2:OnUnInitialize()
end

function c_UMG_Team_Rename_V2:OnShow()
  self:InitTrans()
  self.TeamName = ""
  self:SetWidgetLuaBindingValue("TeamRename_Num", "0/" .. self.TeamMaxNum)
  self:SetWidgetLuaBindingValue("TeamRename_TipsVisi", UE.ESlateVisibility.Collapsed)
  self.WidgetBP.UMG_Btn.Btn_1:WBPSetDisableNotHit(false)
  local TextWidget = self.WidgetBP.Text_Name
  if TextWidget then
    TextWidget:SetIsReadOnly(false)
    TextWidget:SetText("")
    TextWidget:SetFocus()
  end
end

function c_UMG_Team_Rename_V2:InitTrans()
  self:SetWidgetLuaBindingLocalizedText("TeamRename_Title", 1010800011)
  self:SetWidgetLuaBindingLocalizedText("TeamRename_Des", 1010800012)
  self:SetWidgetLuaBindingLocalizedText("TeamRename_Hint", 1010800013)
  self:SetWidgetLuaBindingLocalizedText("TeamRename_OK", 1700000029)
  self:SetWidgetLuaBindingLocalizedText("TeamRename_Cancel", 1700000030)
  self:SetWidgetLuaBindingLocalizedText("TeamRename_Tips", 1011200007)
  self:SetWidgetLuaBindingLocalizedText("UMG_Btn_Btn_1_Key_Console_WBPText", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("UMG_Btn_Btn_2_Key_Console_WBPText", 1000001002)
end

function c_UMG_Team_Rename_V2:OnHidden()
  self.TeamID = nil
  self.TeamName = ""
  self:_ReleaseInputFocus()
end

function c_UMG_Team_Rename_V2:_ReleaseInputFocus()
  local TextWidget = self.WidgetBP and self.WidgetBP.Text_Name
  if TextWidget and TextWidget.HasAnyUserFocus and TextWidget:HasAnyUserFocus() then
    UE.UWidgetBlueprintLibrary.SetFocusToGameViewport()
  end
end

function c_UMG_Team_Rename_V2:SetSelfTeamID(TeamID)
  self.TeamID = TeamID
end

function c_UMG_Team_Rename_V2:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  return true
end

function c_UMG_Team_Rename_V2:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self:CloseWidget()
end

function c_UMG_Team_Rename_V2:BindEvent_UMG_Btn_Btn_1_ButtonClickedEvent()
  self.TeamUISystem:SetTeamName(self.TeamName, self.TeamID)
  self:CloseWidget()
end

function c_UMG_Team_Rename_V2:BindEvent_UMG_Btn_Btn_2_ButtonClickedEvent()
  self:CloseWidget()
end

function c_UMG_Team_Rename_V2:CloseWidget()
  self:_ReleaseInputFocus()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_Team_Rename_V2:_GetSensitiveWordModule()
  if self._SensitiveWordModule == nil then
    self._SensitiveWordModule = self:GetOtherSubModule("SensitiveWord")
  end
  return self._SensitiveWordModule
end

function c_UMG_Team_Rename_V2:_GetTextLength(str, limitNum)
  local SensitiveWord = self:_GetSensitiveWordModule()
  if nil == limitNum and SensitiveWord then
    return SensitiveWord:GetTextLength(str), str
  end
  local GetUtf8CharLength = _SP.SPUtil.GetUtf8CharLength
  local size = 0
  local i = 1
  local cutIndex = #str
  while i <= #str do
    local byte = string.byte(str, i)
    local charBytes = GetUtf8CharLength(byte)
    local charSize
    if SensitiveWord then
      charSize = SensitiveWord:GetTextLength(string.sub(str, i, i + charBytes - 1))
    else
      charSize = byte < 128 and 1 or 2
    end
    if limitNum and limitNum < size + charSize then
      cutIndex = i - 1
      break
    end
    size = size + charSize
    i = i + charBytes
  end
  return size, string.sub(str, 1, cutIndex)
end

function c_UMG_Team_Rename_V2:BindEvent_Text_Name_OnTextChanged(newText)
  newText = tostring(newText or "")
  local TextWidget = self.WidgetBP.Text_Name
  if TextWidget and TextWidget.IsComposing and TextWidget:IsComposing() then
    return
  end
  local _, limitedText = self:_GetTextLength(newText, self.LimitInputNum)
  if limitedText ~= newText then
    newText = limitedText
    if TextWidget then
      TextWidget:SetText(newText)
    end
  end
  self:_RefreshInputState(newText)
end

function c_UMG_Team_Rename_V2:BindEvent_Text_Name_OnTextCommitted(newText)
  newText = tostring(newText or "")
  local TextWidget = self.WidgetBP.Text_Name
  local _, limitedText = self:_GetTextLength(newText, self.LimitInputNum)
  if limitedText ~= newText then
    newText = limitedText
    if TextWidget then
      TextWidget:SetText(newText)
    end
  end
  self:_RefreshInputState(newText)
end

function c_UMG_Team_Rename_V2:_RefreshInputState(newText)
  local Len = self:_GetTextLength(newText)
  if Len > self.TeamMaxNum then
    self:SetWidgetLuaBindingValue("TeamRename_Num", table.concat({
      "<S_Warn22>",
      Len,
      "</>/",
      self.TeamMaxNum
    }))
    self:SetWidgetLuaBindingValue("TeamRename_TipsVisi", UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.UMG_Btn.Btn_1:WBPSetDisableNotHit(true)
    return
  end
  self.TeamName = newText
  self:SetWidgetLuaBindingValue("TeamRename_Num", table.concat({
    Len,
    "/",
    self.TeamMaxNum
  }))
  self:SetWidgetLuaBindingValue("TeamRename_TipsVisi", UE.ESlateVisibility.Collapsed)
  self.WidgetBP.UMG_Btn.Btn_1:WBPSetDisableNotHit(false)
end

return c_UMG_Team_Rename_V2
