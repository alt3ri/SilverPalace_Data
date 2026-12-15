local c_UMG_ItemExchangeUI_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local AnimationTime = 1.33

function c_UMG_ItemExchangeUI_Popup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.Popup = self:GetOtherSubModule("Popup")
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_TextBlock_Title_Text", 1010900180)
  self:SetWidgetLuaBindingLocalizedText("Text_Content_Text", 1010900181)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text", 1010900178)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text", 1010900179)
  self.WidgetBP.UMG_Popup_Bottom_Button.Btn_1.Key_Console:WBPSetText(self:ReplaceButtonIcon("Gamepad_FaceButton_Bottom"))
  self.WidgetBP.UMG_Popup_Bottom_Button.Btn_2.Key_Console:WBPSetText(self:ReplaceButtonIcon("Gamepad_FaceButton_Right"))
  self.MultiExchangeSystem = self:GetSubModuleSystem("MultiExchange")
end

function c_UMG_ItemExchangeUI_Popup:OnUnInitialize()
end

function c_UMG_ItemExchangeUI_Popup:OnShow()
  self:_RegisterCompleteDelegate()
end

function c_UMG_ItemExchangeUI_Popup:OnHidden()
  self:_UnRegisterCompleteDelegate()
  if self.CoreTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
end

function c_UMG_ItemExchangeUI_Popup:_RegisterCompleteDelegate()
  if self._complete_bind then
    return
  end
  self._complete_bind = self.ParentSubModule.ItemExchangeModule:RegisterOnMultiItemExchangeCompleteDelegate(self, self._OnExchangeComplete)
end

function c_UMG_ItemExchangeUI_Popup:_UnRegisterCompleteDelegate()
  if self._complete_bind then
    self.ParentSubModule.ItemExchangeModule:UnRegisterOnMultiItemExchangeCompleteDelegate(self._complete_bind)
    self._complete_bind = nil
  end
end

function c_UMG_ItemExchangeUI_Popup:InitData(args, CanExchange, LuaObj, LuaFunc)
  self.DataList = args
  self.CanExchange = CanExchange
  self.LuaObj = LuaObj
  self.LuaFunc = LuaFunc
  self.ControllerIDs = {}
  self.IsCloseing = false
  self.WidgetBP.UMG_Popup_Bottom_Button.Btn_1:WBPSetDisable(not self.CanExchange)
  if not self.DataList or 0 == #self.DataList then
    _SP.Logger.LogWarn("c_UMG_ItemExchangeUI_Popup:SetItemExchangeList InDataList is nil")
    return
  end
  self.WidgetBP.UniFallView_Item:BP_SetListItems(#self.DataList)
  local NavigationId = self.WidgetBP.UniFallView_Item:IsScrollable() and 1 or 0
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, NavigationId, true)
  self.ParentSubModule:OpenWidget("UMG_ItemExchangeUI_Popup")
end

function c_UMG_ItemExchangeUI_Popup:BindEvent_UniFallView_Item_BP_OnEntryInitialized(Index, Widget, EntryControllerID)
  Index = Index + 1
  local Data = self.DataList[Index]
  if Data then
    local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
    if not EntryController then
      _SP.Logger.LogWarn("c_UMG_ItemExchangeUI_Popup:BindEvent_UniFallView_Item_BP_OnEntryInitialized EntryController is nil")
      return
    end
    EntryController:SetItemExchangeList(Data)
  end
  self.ControllerIDs[Index] = EntryControllerID
end

function c_UMG_ItemExchangeUI_Popup:BindEvent_UniFallView_Item_BP_OnEntryReleased(Index, Widget, EntryControllerID)
  self.ControllerIDs[Index + 1] = nil
end

function c_UMG_ItemExchangeUI_Popup:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnClicked()
  if self.IsCloseing then
    return
  end
  self:CloseSelfWidget()
end

function c_UMG_ItemExchangeUI_Popup:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  if self.IsCloseing then
    return
  end
  self:CloseSelfWidget()
end

function c_UMG_ItemExchangeUI_Popup:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent()
  if self.IsCloseing then
    return
  end
  if not self.MultiExchangeSystem then
    return
  end
  if self.CanExchange then
    self:StartConfirm()
  else
    self:ShowToastWidgetByID(1880000144)
  end
end

function c_UMG_ItemExchangeUI_Popup:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent()
  if self.IsCloseing then
    return
  end
  self:CloseSelfWidget()
end

function c_UMG_ItemExchangeUI_Popup:BindEvent_Button_LS_OnClicked()
  local RewardIdList = {}
  for _, Data in pairs(self.DataList) do
    for i, v in ipairs(Data.SourceItemDataList) do
      RewardIdList[#RewardIdList + 1] = tonumber(v.ItemID)
    end
    for i, v in ipairs(Data.TargetItemDataList) do
      RewardIdList[#RewardIdList + 1] = tonumber(v.ItemID)
    end
  end
  local args = {ItemListIds = RewardIdList, CurClickIndex = 1}
  local Popup = self:GetOtherSubModule("Popup")
  if Popup then
    Popup:OnShowPropsTips(args)
  end
end

function c_UMG_ItemExchangeUI_Popup:StartConfirm()
  self.IsCloseing = true
  for _, ControllerID in pairs(self.ControllerIDs) do
    local EntryController = self.ViewModel:GetWidgetLuaObjectByID(ControllerID)
    if not EntryController then
      _SP.Logger.LogWarn("c_UMG_ItemExchangeUI_Popup:BindEvent_UniFallView_Item_BP_OnEntryInitialized EntryController is nil")
      return
    end
    EntryController:StartAnimation()
  end
  if self.CoreTickHandle == nil then
    self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  end
  self.TickTime = 0
end

function c_UMG_ItemExchangeUI_Popup:OnCoreTick(dt)
  self.TickTime = self.TickTime + dt
  if self.TickTime >= AnimationTime then
    self:AnimationEnd()
  end
end

function c_UMG_ItemExchangeUI_Popup:AnimationEnd()
  if self.CoreTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  self.MultiExchangeSystem:OnConfirm()
end

function c_UMG_ItemExchangeUI_Popup:_OnExchangeComplete(result, fail_index, results, msg, request_entries)
  local is_success = 0 == result and (nil == fail_index or -1 == fail_index)
  if not is_success then
    _SP.Logger.LogWarn("c_UMG_ItemExchangeUI_Popup:_OnExchangeComplete: result=%s, fail_index=%s", tostring(result), tostring(fail_index))
  end
  self:CloseSelfWidget()
  if self.LuaObj and self.LuaFunc and type(self.LuaFunc) == "function" then
    self.LuaFunc(self.LuaObj, result, fail_index, results, msg, request_entries)
  end
end

function c_UMG_ItemExchangeUI_Popup:CloseSelfWidget()
  if self.ParentSubModule then
    self.ParentSubModule:CloseWidget("UMG_ItemExchangeUI_Popup")
    self.ParentSubModule:TryExitSystem()
  end
end

function c_UMG_ItemExchangeUI_Popup:OnExitKeyExecute()
  self:CloseSelfWidget()
end

function c_UMG_ItemExchangeUI_Popup:ShowToastWidgetByID(trans_index)
  if self.Popup == nil then
    _SP.Logger.LogError("SM_Common_CharacterTraining:ShowToastWidgetByID: Popup module not found")
    return
  end
  self.Popup:ShowToastWidgetByID(trans_index)
end

function c_UMG_ItemExchangeUI_Popup:ReplaceButtonIcon(ButtonName)
  return "<img id=\"" .. tostring(ButtonName) .. "\"/>"
end

return c_UMG_ItemExchangeUI_Popup
