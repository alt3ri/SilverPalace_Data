local c_UMG_AffinityUI_Memoir_Item_Detail = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SuspensionPrompt_ItemBase)

function c_UMG_AffinityUI_Memoir_Item_Detail:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Toggle_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Toggle_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.AffinityMainUI = self:GetSubModuleSystem("AffinityMainUI")
  if not self.AffinityMainUI then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_Memoir_Item_Detail:AffinityMainUI is nil")
  end
  self.AffinityModule = self.ParentSubModule:GetOtherSubModule("Affinity")
  if not self.AffinityModule then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_Memoir_Item_Detail:AffinityModule is nil")
  end
  self:SetWidgetLuaBindingLocalizedText("Btn_Toggle_WBPText", 1951000199)
  self:SetWidgetLuaBindingLocalizedText("Btn_Toggle_UMG_InputPrompt_Txt_Key_Text", 1000001004)
end

function c_UMG_AffinityUI_Memoir_Item_Detail:OnUnInitialize()
end

function c_UMG_AffinityUI_Memoir_Item_Detail:OnShow()
end

function c_UMG_AffinityUI_Memoir_Item_Detail:OnHidden()
  _SP.Logger.LogFormat("c_UMG_AffinityUI_Memoir_Item_Detail:OnHidden")
  if not self.AffinityModule then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_Memoir_Item_Detail:OnHidden AffinityModule is nil")
    return
  end
  if self.MemoirEventsChangedBindID then
    self.AffinityModule:UnRegisterOnMemoirEventsChanged(self.MemoirEventsChangedBindID)
    self.MemoirEventsChangedBindID = nil
  end
end

function c_UMG_AffinityUI_Memoir_Item_Detail:GetbFavorite(RecordID)
  local CharUID = self.AffinityMainUI:GetCurrentCharacterUID()
  if not CharUID or CharUID <= 0 then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_Memoir_Item_Detail:GetbFavorite CharUID is invalid.")
    return
  end
  local MemoirEvents = self.AffinityModule:GetMemoirEventsByCharacterUID(CharUID) or {}
  for i = 1, #MemoirEvents do
    if MemoirEvents[i].RecordID == RecordID then
      return MemoirEvents[i].bFavorite
    end
  end
  _SP.Logger.LogWarn("c_UMG_AffinityUI_Memoir_Item_Detail:GetbFavorite RecordID is invalid. RecordID:" .. tostring(RecordID))
  return false
end

function c_UMG_AffinityUI_Memoir_Item_Detail:SetShowData(MemoirEvent)
  self:SetWidgetLuaBindingLocalizedText("Text_Title_Text", 1951000203, nil, MemoirEvent.CompanionDays)
  self:SetWidgetLuaBindingLocalizedText("Text_Content_Text", MemoirEvent.ContentID)
  self.RecordID = MemoirEvent.RecordID
  self.bFavorite = self:GetbFavorite(self.RecordID)
  self:ProcessFavorite()
  if not self.AffinityModule then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_Memoir_Item_Detail:SetShowData AffinityModule is nil")
    return
  end
  if self.MemoirEventsChangedBindID then
    self.AffinityModule:UnRegisterOnMemoirEventsChanged(self.MemoirEventsChangedBindID)
    self.MemoirEventsChangedBindID = nil
  end
  self.MemoirEventsChangedBindID = self.AffinityModule:RegisterOnMemoirEventsChanged(self, self.OnMemoirEventsChanged, MemoirEvent.RecordID)
end

function c_UMG_AffinityUI_Memoir_Item_Detail:InterfaceDisplay()
  _SP.Logger.LogFormat("c_UMG_AffinityUI_Memoir_Item_Detail:InterfaceDisplay")
end

function c_UMG_AffinityUI_Memoir_Item_Detail:OnMemoirEventsChanged(CharacterUIID, RecordID)
  local CharUID = self.AffinityMainUI:GetCurrentCharacterUID()
  if not CharUID or CharUID <= 0 then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_Memoir_Item_Detail:OnMemoirEventsChanged CharUID is invalid.")
    return
  end
  if CharUID ~= CharacterUIID then
    return
  end
  if RecordID ~= self.RecordID then
    return
  end
  self.bFavorite = not self.bFavorite
  self:ProcessFavorite()
end

function c_UMG_AffinityUI_Memoir_Item_Detail:BindEvent_Btn_Toggle_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_Memoir_Item_Detail:BindEvent_Btn_Toggle_ButtonClickedEvent")
  if not self.AffinityModule then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_Memoir_Item_Detail:BindEvent_Btn_Toggle_ButtonClickedEvent AffinityModule is nil")
    return
  end
  if not self.AffinityMainUI then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_Memoir_Item_Detail:BindEvent_Btn_Toggle_ButtonClickedEvent is nil")
    return
  end
  local CharUID = self.AffinityMainUI:GetCurrentCharacterUID()
  if not CharUID or CharUID <= 0 then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_Memoir_Item_Detail:BindEvent_Btn_Toggle_ButtonClickedEvent CharUID is invalid.")
    return
  end
  self.AffinityModule:ReqMemoirFavorite(CharUID, self.RecordID, not self.bFavorite)
end

function c_UMG_AffinityUI_Memoir_Item_Detail:ProcessFavorite()
  self.WidgetBP.Btn_Toggle:WBPSetActive(self.bFavorite)
end

return c_UMG_AffinityUI_Memoir_Item_Detail
